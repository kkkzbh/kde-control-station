#!/usr/bin/env bash
# Load the applet on the running Plasma, outside any panel, and fail on QML errors.
#
# Builds the package into a throwaway prefix, runs it in plasmawindowed with that
# prefix first on XDG_DATA_DIRS (the installed copy, if any, is not touched), keeps it
# open for $SECONDS_OPEN seconds so every page is instantiated, then closes it and
# reports every QML warning. Exit 1 if any line matches an error pattern.
#   tests/load.sh [--keep]      --keep: leave the window open and print its PID
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/kcs-load.XXXXXX")
seconds_open=${SECONDS_OPEN:-12}
id=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["KPlugin"]["Id"])' "$src/package/metadata.json")

# plasmawindowed is single-instance: a second launch hands over to the first and exits.
if pgrep -f "plasmawindowed $id" >/dev/null; then
    echo "plasmawindowed $id is already running; close it first"; exit 2
fi

cp -r "$src" "$work/src"
(cd "$work/src" && python3 -W ignore ./kpac i18n --no-merge >/dev/null)
cmake -S "$work/src" -B "$work/build" -DCMAKE_INSTALL_PREFIX="$work/root" >/dev/null
cmake --install "$work/build" >/dev/null 2>&1

XDG_DATA_DIRS="$work/root/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" \
QT_FORCE_STDERR_LOGGING=1 plasmawindowed "$id" >"$work/run.log" 2>&1 &
pid=$!
if [ "${1:-}" = --keep ]; then echo "pid $pid  log $work/run.log"; exit 0; fi
sleep "$seconds_open"
kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true

# Paths inside the package, shown relative to it.
sed -E "s#file://$work/root/share/plasma/plasmoids/$id/contents/##" "$work/run.log" \
    | sort | uniq -c | sort -rn >"$work/report.txt"
[ -s "$work/run.log" ] || { echo "FAIL: no output at all; the applet probably never started"; exit 1; }
cat "$work/report.txt"
if grep -qE 'TypeError|ReferenceError|is not a type|Unable to assign|is not installed|failed to create|Cannot assign|module ".*" is not' "$work/report.txt"; then
    echo "FAIL: QML errors above (log: $work/run.log)"; exit 1
fi
echo "OK: $id loaded without QML errors"
rm -rf "$work"
