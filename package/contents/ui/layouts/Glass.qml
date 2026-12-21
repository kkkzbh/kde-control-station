import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.bluezqt as BluezQt
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.private.volume as Vol
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.private.mpris as Mpris
import org.kde.kitemmodels as KItemModels
import org.kde.kdeconnect as KdeConnect
import org.kde.plasma.plasma5support as Plasma5Support

import "../components" as Components
import "../glass"
import "../js/funcs.js" as Funcs

// The macOS 27 Control Center: separate glass modules on a 4-column grid, no panel
// behind them. Rows close up when a module is switched off in the settings.
Column {
    id: glassLayout
    spacing: Metrics.gap
    width: Metrics.gridWidth

    // Backends. funcs.js reads `network`, `isAirplane`, `btManager` and
    // `notificationSettings` from this scope.
    Components.Network { id: network; visible: false }
    property QtObject btManager: BluezQt.Manager
    NotificationManager.Settings { id: notificationSettings }

    readonly property bool wifiAvailable: network.availableDevices.wirelessDeviceAvailable
    readonly property bool wifiOn: !PlasmaNM.Configuration.airplaneModeEnabled
        && network.enabledConnections.wirelessHwEnabled && network.enabledConnections.wirelessEnabled
    readonly property bool isAirplane: PlasmaNM.Configuration.airplaneModeEnabled
    readonly property var btStatus: Funcs.getBtDevice()
    readonly property bool dndOn: Funcs.checkInhibition()

    function open(page) {
        const h = (page.contentItemHeight ?? 0) + (page.headerHeight ?? 0);
        fullRep.togglePage(fullRep.defaultInitialWidth, h > 0 ? h : 400, page);
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        onNewData: sourceName => disconnectSource(sourceName)
        function exec(cmd) { connectSource(cmd) }
    }

    // Wi-Fi and Bluetooth, with Now Playing beside them.
    Row {
        spacing: Metrics.gap
        Column {
            spacing: Metrics.gap
            ToggleModule {
                title: glassLayout.isAirplane ? i18n("Airplane Mode") : i18n("Wi-Fi")
                subtitle: Funcs.getNetworkConnectionName()
                icon: glassLayout.isAirplane ? "network-flightmode-on" : network.activeConnectionIcon
                checked: glassLayout.isAirplane || glassLayout.wifiOn
                toggleable: glassLayout.wifiAvailable
                onToggled: {
                    if (glassLayout.isAirplane) {
                        network.handler.enableAirplaneMode(false);
                        PlasmaNM.Configuration.airplaneModeEnabled = false;
                    } else {
                        network.handler.enableWireless(!glassLayout.wifiOn);
                    }
                }
                onOpened: fullRep.togglePage(fullRep.defaultInitialWidth, 400, networkPage)
            }
            ToggleModule {
                title: i18n("Bluetooth")
                subtitle: glassLayout.btStatus.message
                icon: "network-bluetooth-symbolic"
                checked: BluezQt.Manager.bluetoothOperational
                toggleable: BluezQt.Manager.adapters.length > 0
                onToggled: Funcs.toggleBluetooth()
                onOpened: fullRep.togglePage(fullRep.defaultInitialWidth, 400, bluetoothPage)
            }
        }
        MediaModule {
            visible: root.showMediaPlayer
            track: mediaPlayerPage.track
            artist: mediaPlayerPage.artist
            artUrl: mediaPlayerPage.albumArt
            playing: mediaPlayerPage.isPlaying
            canPrevious: mediaPlayerPage.canGoPrevious
            canNext: mediaPlayerPage.canGoNext
            canPlayPause: mediaPlayerPage.isPlaying ? mediaPlayerPage.canPause : mediaPlayerPage.canPlay
            onPrevious: mediaPlayerPage.previous()
            onPlayPause: mediaPlayerPage.togglePlaying()
            onNext: mediaPlayerPage.next()
            onOpened: fullRep.togglePage(fullRep.defaultInitialWidth, fullRep.defaultInitialHeight, mediaPlayerPage)
        }
    }

    // Focus, Night Light, Dark Mode.
    Row {
        spacing: Metrics.gap
        ToggleModule {
            visible: root.showDnd
            title: i18n("Do Not Disturb")
            subtitle: ""
            icon: "weather-clear-night-symbolic"
            checked: glassLayout.dndOn
            onToggled: Funcs.toggleDnd()
            onOpened: Funcs.toggleDnd()
        }
        RoundModule {
            visible: root.showNightLight
            icon: "redshift-status-on-symbolic"
            toolTip: i18n("Night Light")
            checked: nightLightPage.control.running
            onClicked: glassLayout.open(nightLightPage)
        }
        RoundModule {
            visible: root.showColorSwitcher
            icon: Qt.resolvedUrl("../icons/feather/dark-mode.svg")
            toolTip: i18n("Dark Mode")
            checked: root.isDarkTheme
            onClicked: {
                const scheme = root.isDarkTheme ? root.generalLightTheme : root.generalDarkTheme;
                const command = root.preferChangeGlobalTheme ? "plasma-apply-lookandfeel -a " : "plasma-apply-colorscheme ";
                executable.exec(`${command}"${scheme}"`);
                root.isDarkTheme = !root.isDarkTheme;
            }
        }
    }

    // Display
    ScreenBrightnessControl { id: brightness; isSilent: false }
    Connections {
        id: displays
        target: brightness.displays
        property var main: null
        function update() {
            if (!target || target.rowCount() === 0) { main = null; return; }
            const role = name => target.KItemModels.KRoleNames.role(name);
            const index = target.index(0, 0);
            main = {
                displayName: target.data(index, role("displayName")),
                label: target.data(index, role("label")),
                brightness: target.data(index, role("brightness")),
                maxBrightness: target.data(index, role("maxBrightness")),
            };
        }
        function onDataChanged() { update() }
        function onModelReset() { update() }
        function onRowsInserted() { update() }
        function onRowsRemoved() { update() }
        Component.onCompleted: update()
    }
    SliderModule {
        visible: root.showBrightness && brightness.isBrightnessAvailable && displays.main !== null
        title: i18n("Display")
        leadingIcon: "brightness-low-symbolic"
        trailingIcon: "brightness-high-symbolic"
        from: displays.main && displays.main.maxBrightness > 100 ? 1 : 0
        to: displays.main ? displays.main.maxBrightness : 100
        value: displays.main ? displays.main.brightness : 0
        onMoved: value => brightness.setBrightness(displays.main.displayName, Math.round(value))
        onOpened: glassLayout.open(brightnessControlPage)
    }

    // Sound
    SliderModule {
        id: sound
        readonly property var sink: Vol.PreferredDevice.sink
        visible: root.showVolume && sink && sink.name !== "auto_null"
        title: i18n("Sound")
        leadingIcon: sink && sink.muted ? "audio-volume-muted-symbolic" : "audio-volume-low-symbolic"
        trailingIcon: "audio-volume-high-symbolic"
        buttonIcon: "audio-card-symbolic"
        to: 100
        value: sink ? (sink.muted ? 0 : Math.round(sink.volume / Vol.PulseAudio.NormalVolume * 100)) : 0
        onMoved: value => {
            sink.muted = value === 0;
            sink.volume = value * Vol.PulseAudio.NormalVolume / 100;
        }
        onDraggingChanged: if (!dragging) volumePage.playFeedback(sink.Index)
        onLeadingClicked: sink.muted = !sink.muted
        onOpened: glassLayout.open(volumePage)
    }

    // Single controls.
    Flow {
        width: Metrics.gridWidth
        spacing: Metrics.gap
        // From the settings, not visibleChildren: that empties whenever the layout
        // itself is hidden behind a detail page, and would latch the row hidden.
        visible: root.showScreenshot || root.showKDEConnect || root.showCmd1 || root.showCmd2 || root.showSessionActions
        RoundModule {
            visible: root.showScreenshot
            icon: "camera-photo-symbolic"
            toolTip: i18n("Screenshot")
            onClicked: {
                if (root.hideWidgetBeforeScreenshot) root.closeGlass();
                executable.exec(root.screenshotCommand || "spectacle");
            }
        }
        RoundModule {
            visible: root.showKDEConnect
            icon: "kdeconnect-symbolic"
            toolTip: i18n("KDE Connect")
            onClicked: KdeConnect.OpenConfig.openConfiguration()
        }
        RoundModule {
            visible: root.showCmd1
            icon: root.cmdIcon1
            toolTip: root.cmdTitle1
            onClicked: executable.exec(root.cmdRun1)
        }
        RoundModule {
            visible: root.showCmd2
            icon: root.cmdIcon2
            toolTip: root.cmdTitle2
            onClicked: executable.exec(root.cmdRun2)
        }
        RoundModule {
            visible: root.showSessionActions
            icon: "system-shutdown-symbolic"
            toolTip: i18n("Power Off")
            onClicked: fullRep.togglePage(300, 400, systemSessionActionsPage)
        }
    }

    PillButton {
        x: (Metrics.gridWidth - width) / 2
        text: i18n("Edit Controls…")
        onClicked: {
            root.closeGlass();
            Plasmoid.internalAction("configure").trigger();
        }
    }
}
