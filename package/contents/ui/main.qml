import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "js/colorType.js" as ColorType
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.controlstation
import "glass" as Glass

PlasmoidItem {
    id: root
    
    clip: true

    // PROPERTIES
    property bool animations: plasmoid.configuration.animations
    property bool enableTransparency: Plasmoid.configuration.transparency
    property int transparencyLevel: Plasmoid.configuration.transparencyLevel
    property bool showBorders: Plasmoid.configuration.showBorders
    property var animationDuration: Kirigami.Units.veryShortDuration

    property bool preferChangeGlobalTheme: Plasmoid.configuration.preferChangeGlobalTheme
    property string generalLightTheme: preferChangeGlobalTheme ? Plasmoid.configuration.lightGlobalTheme : Plasmoid.configuration.lightTheme
    property string generalDarkTheme: preferChangeGlobalTheme ? Plasmoid.configuration.darkGlobalTheme : Plasmoid.configuration.darkTheme

    property var scale: Plasmoid.configuration.scale * 1 / 100
    property int fullRepWidth: { 
        switch (plasmoid.configuration.layout) {
            case 0: return 420 * scale;
            case 3: return 330 * scale;
            case 4: return 330 * scale; //custom/
            case 5: return Glass.Metrics.gridWidth;
            default: return 380 * scale
        }
    }
    property int fullRepHeight: 380 * scale
    property int sectionHeight: 180 * scale

    property int largeSpacing: 12 * scale
    property int mediumSpacing: 8 * scale
    property int smallSpacing: 6 * scale

    property int buttonMargin: 4 * scale
    property int buttonHeight: 48 * scale

    property int largeFontSize: 15 * scale
    property int mediumFontSize: 13 * scale
    property int smallFontSize: 11 * scale

    property int itemSpacing: 8

    // COlors variables
    property color themeBgColor: Kirigami.Theme.backgroundColor
    property color themeHighlightColor: Kirigami.Theme.highlightColor
    property bool isDarkTheme: ColorType.isDark(themeBgColor)
    property color disabledBgColor: isDarkTheme ? Qt.rgba(255, 255, 255, 0.15) : Qt.rgba(0, 0, 0, 0.15)
    property color redColor: Kirigami.Theme.negativeTextColor
    
    // Main Icon
     Plasmoid.icon: Plasmoid.configuration.useCustomButtonImage ? Plasmoid.configuration.customButtonImage : Plasmoid.configuration.icon
    
    // Components
    property bool showKDEConnect: Plasmoid.configuration.showKDEConnect
    property bool showNightLight: Plasmoid.configuration.showNightLight
    property bool showColorSwitcher: Plasmoid.configuration.showColorSwitcher
    property bool showDnd: Plasmoid.configuration.showDnd
    property bool showVolume: Plasmoid.configuration.showVolume
    property bool showBrightness: Plasmoid.configuration.showBrightness
    property bool showMediaPlayer: Plasmoid.configuration.showMediaPlayer
    property bool showAvatar: Plasmoid.configuration.showAvatar
    property bool showBattery: Plasmoid.configuration.showBattery
    property bool showSessionActions: Plasmoid.configuration.showSessionActions
    property bool showScreenshot: Plasmoid.configuration.showScreenshot
    property bool showCmd1: Plasmoid.configuration.showCmd1
    property bool showCmd2: Plasmoid.configuration.showCmd2
    property bool showPercentage: Plasmoid.configuration.showPercentage
    
    property string cmdRun1: Plasmoid.configuration.cmdRun1
    property string cmdTitle1: Plasmoid.configuration.cmdTitle1
    property string cmdIcon1: Plasmoid.configuration.cmdIcon1
    property string cmdRun2: Plasmoid.configuration.cmdRun2
    property string cmdTitle2: Plasmoid.configuration.cmdTitle2
    property string cmdIcon2: Plasmoid.configuration.cmdIcon2

    property bool volume_widget_flat: Plasmoid.configuration.volume_widget_flat
    property bool volume_widget_title: Plasmoid.configuration.volume_widget_title
    property bool volume_widget_thin: Plasmoid.configuration.volume_widget_thin
    property bool brightness_widget_flat: Plasmoid.configuration.brightness_widget_flat
    property bool brightness_widget_title: Plasmoid.configuration.brightness_widget_title
    property bool brightness_widget_thin: Plasmoid.configuration.brightness_widget_thin

    property bool useSystemColorsOnToggles: Plasmoid.configuration.useSystemColorsOnToggles
    property bool useSystemColorsOnSliders: Plasmoid.configuration.useSystemColorsOnSliders
    property color toggleButtonsColor: Plasmoid.configuration.toggleButtonsColor
    property color toggleButtonsIconColor: Plasmoid.configuration.toggleButtonsIconColor
    property color slidersColor: Plasmoid.configuration.slidersColor
    property bool usePlasmaSliders: Plasmoid.configuration.usePlasmaSliders

    property bool hideWidgetBeforeScreenshot: Plasmoid.configuration.hideWidgetOnScreenshot
    property string screenshotCommand: Plasmoid.configuration.screenshotCommand

    property bool editingLayout: false

    // Enables quick action(triggering action when clicking icon) on Quick toggle buttons
    property bool enableQuickActions: Plasmoid.configuration.enableQuickActions

    readonly property var layouts: {
        "Default": 0, 
        "ControlCenter": 1,
        "Flat": 2,
        "Tahoe": 3,
        "Custom": 4,
        "Glass": 5
    }

    readonly property bool inPanel: (Plasmoid.location === PlasmaCore.Types.TopEdge
        || Plasmoid.location === PlasmaCore.Types.RightEdge
        || Plasmoid.location === PlasmaCore.Types.BottomEdge
        || Plasmoid.location === PlasmaCore.Types.LeftEdge)

    
    switchHeight: fullRepWidth
    switchWidth: fullRepWidth
    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation
    fullRepresentation: FullRepresentation { }
    compactRepresentation: CompactRepresentation {}

    /*
     * The Glass layout (macOS 27) has no panel behind its modules, which Plasma's
     * applet popup cannot do: that popup always draws a background. In the panel it
     * opens in its own backgroundless window instead, and asks the compositor to
     * blur only behind the modules. Every way of expanding the applet (click,
     * global shortcut) is routed to that window.
     */
    readonly property bool useGlassPopup: inPanel && Plasmoid.configuration.layout == layouts.Glass
    property Item glassAnchor: null   // the panel button, set by CompactRepresentation

    function toggleGlass() {
        if (glassPopup.visible) {
            closeGlass();
        } else if (Date.now() - glassPopup.hiddenAt > 250) {
            // A click on the panel button first deactivates (and so hides) the
            // popup; that same click must not open it again.
            glassPopup.visible = true;
            glassPopup.requestActivate();
        }
    }
    function closeGlass() {
        glassPopup.visible = false;
    }

    onExpandedChanged: {
        if (root.expanded && useGlassPopup) {
            root.expanded = false;
            toggleGlass();
        }
    }

    PlasmaCore.Dialog {
        id: glassPopup
        visible: false
        visualParent: root.glassAnchor
        location: Plasmoid.location
        type: PlasmaCore.Dialog.AppletPopup
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: true
        flags: Qt.WindowStaysOnTopHint
        title: Plasmoid.title
        property double hiddenAt: 0
        onVisibleChanged: if (!visible) hiddenAt = Date.now()

        mainItem: Item {
            readonly property int margin: Glass.Metrics.popupMargin
            width: glassContent.Layout.preferredWidth + 2 * margin
            height: glassContent.Layout.preferredHeight + 2 * margin

            // Behind detail pages (network list, devices, …).
            Glass.GlassModule {
                x: parent.margin
                y: parent.margin
                width: glassContent.width
                height: glassContent.height
                radius: Glass.Metrics.largeRadius
                tint: 0.16
                interactive: false
                visible: glassContent.activePage !== glassContent.mainPage
            }

            FullRepresentation {
                id: glassContent
                x: parent.margin
                y: parent.margin
                width: Layout.preferredWidth
                height: Layout.preferredHeight
                expanded: glassPopup.visible
                layoutActive: root.useGlassPopup
            }

            Keys.onEscapePressed: root.closeGlass()
        }
    }

    GlassRegion {
        id: glassRegion
        window: glassPopup
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Edit Layout")
            icon.name: "document-edit-symbolic"
            visible: (Plasmoid.immutability !== PlasmaCore.Types.SystemImmutable) 
                     && Plasmoid.configuration.layout == layouts.Custom
            onTriggered: root.editingLayout = true
        }
    ]
}
