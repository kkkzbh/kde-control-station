import QtQuick
import Qt5Compat.GraphicalEffects

// One piece of Liquid Glass, as in the macOS 27 Control Center: a faintly white,
// translucent body and a bright rim that is strongest along the top edge. The
// compositor blurs only what lies behind it (GlassPopup lists every module in its
// GlassRegion); between modules the desktop shows through untouched.
Item {
    id: glass

    property real radius: Math.min(width, height) / 2
    property bool interactive: true
    readonly property bool pressed: mouse.pressed
    readonly property bool hovered: mouse.containsMouse
    // Opacity of the white body over the blurred backdrop.
    property real tint: 0.12

    default property alias content: body.data
    signal clicked()

    // The popup's GlassRegion (main.qml), found through the context chain; absent
    // when this module is shown somewhere without one.
    readonly property var region: typeof glassRegion !== "undefined" ? glassRegion : null
    Component.onCompleted: if (region) region.add(glass)
    Component.onDestruction: if (region) region.remove(glass)

    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: Qt.rgba(1, 1, 1, glass.tint + (glass.pressed ? 0.10 : glass.hovered ? 0.05 : 0))
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    // Faint rim all round.
    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
    }

    // Specular rim: light catches the top-left and bottom-right of the edge, the
    // sides between stay dim, as on macOS 27 glass.
    Rectangle {
        id: rim
        anchors.fill: parent
        radius: glass.radius
        color: "transparent"
        border.width: 1.5
        border.color: Qt.rgba(1, 1, 1, 0.85)
        visible: false
    }
    LinearGradient {
        id: rimMask
        anchors.fill: parent
        visible: false
        start: Qt.point(0, 0)
        end: Qt.point(width, height)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "white" }
            GradientStop { position: 0.30; color: Qt.rgba(1, 1, 1, 0.15) }
            GradientStop { position: 0.70; color: Qt.rgba(1, 1, 1, 0.15) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.7) }
        }
    }
    OpacityMask {
        anchors.fill: parent
        source: rim
        maskSource: rimMask
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: glass.interactive
        hoverEnabled: true
        onClicked: glass.clicked()
    }

    // Content goes above the module's own mouse area, so its controls get clicks first.
    Item {
        id: body
        anchors.fill: parent
    }
}
