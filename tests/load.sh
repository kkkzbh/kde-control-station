#!/usr/bin/env bash
# Load the applet on the running Plasma, outside any panel, and fail on QML errors.
#
# Builds the package into a throwaway prefix and runs it in plasmawindowed with that
# prefix first on XDG_DATA_DIRS (an installed copy, if any, is not touched). Each of
# the five layouts is loaded in turn by changing the default of the "layout" entry in
# the throwaway copy, so no user configuration is read or written. Every QML warning
# is reported; exit 1 if any line matches an error pattern.
#   tests/load.sh                  all layouts, SECONDS_OPEN (default 10) seconds each
#   LAYOUTS="3" tests/load.sh      only the Tahoe layout
#   tests/load.sh --keep [N]       open layout N (default 0) and leave it running
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/kcs-load.XXXXXX")
seconds_open=${SECONDS_OPEN:-10}
names=(Default ControlCenter Flat Tahoe Custom Glass)
id=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["KPlugin"]["Id"])' "$src/package/metadata.json")

# plasmawindowed is single-instance: a second launch hands over to the first and exits.
if pgrep -f "plasmawindowed $id" >/dev/null; then
    echo "plasmawindowed $id is already running; close it first"; exit 2
fi

cp -r "$src" "$work/src"
(cd "$work/src" && python3 -W ignore ./kpac i18n --no-merge >/dev/null)
build() { "$@" >"$work/build.log" 2>&1 || { echo "build failed: $*"; tail -30 "$work/build.log"; exit 1; }; }
build cmake -S "$work/src" -B "$work/build" -DCMAKE_INSTALL_PREFIX="$work/root"
build cmake --build "$work/build" -j"$(nproc)"
build cmake --install "$work/build"
pkg=$work/root/share/plasma/plasmoids/$id

set_layout() {
    python3 - "$pkg/contents/config/main.xml" "$1" <<'PY'
import re, sys
path, n = sys.argv[1], sys.argv[2]
s = open(path).read()
s, k = re.subn(r'(<entry name="layout" type="Int">\s*<label>[^<]*</label>\s*<default>)\d+(</default>)', r'\g<1>' + n + r'\2', s)
assert k == 1, "layout entry not found in main.xml"
open(path, 'w').write(s)
PY
}
run() {  # run <log>; starts plasmawindowed in the background, sets $pid
    XDG_DATA_DIRS="$work/root/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" \
    QML_IMPORT_PATH="$(echo "$work"/root/lib*/qt6/qml)" \
    QT_FORCE_STDERR_LOGGING=1 plasmawindowed "$id" >"$1" 2>&1 &
    pid=$!
}

if [ "${1:-}" = --keep ]; then
    set_layout "${2:-0}"; run "$work/run.log"; echo "pid $pid  log $work/run.log"; exit 0
fi

fail=0
for n in ${LAYOUTS:-0 1 2 3 4 5}; do
    set_layout "$n"; log=$work/layout-$n.log
    run "$log"; sleep "$seconds_open"
    kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true
    echo "== layout $n (${names[$n]})"
    if [ ! -s "$log" ]; then echo "  FAIL: no output at all; the applet probably never started"; fail=1; continue; fi
    sed -E "s#file://$pkg/contents/##" "$log" | sort | uniq -c | sort -rn | sed 's/^/  /' | tee "$log.report"
    if grep -qE 'TypeError|ReferenceError|is not a type|Unable to assign|is not installed|failed to create|Cannot assign|module ".*" is not' "$log.report"; then
        echo "  FAIL: QML errors in layout $n"; fail=1
    fi
done
if [ "$fail" = 0 ]; then echo "OK: $id loaded without QML errors"; rm -rf "$work"; else echo "logs: $work"; fi
exit "$fail"
