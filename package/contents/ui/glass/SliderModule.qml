import QtQuick
import org.kde.kirigami as Kirigami

// A full-width slider (Display, Sound): a title, then a thin white bar without a knob
// between two glyphs. Dragging or clicking anywhere on the bar sets the value. An
// optional round button at the end opens the detail page (output devices).
GlassModule {
    id: slider

    property string title
    property var leadingIcon
    property var trailingIcon
    property var buttonIcon            // empty: no end button
    property real from: 0
    property real to: 100
    property real value: 0
    readonly property bool dragging: barMouse.pressed

    signal moved(real value)
    signal leadingClicked()
    signal opened()

    width: Metrics.gridWidth
    height: Metrics.sliderHeight
    radius: Metrics.largeRadius
    onClicked: opened()

    Text {
        x: 16
        y: 9
        text: slider.title
        color: Metrics.text
        font.pixelSize: Metrics.titleSize
        font.weight: Font.DemiBold
    }

    Item {
        id: row
        x: 12
        width: parent.width - 24
        height: 24
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 7

        Kirigami.Icon {
            id: lead
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            source: slider.leadingIcon
            isMask: true
            color: Metrics.text
            MouseArea { anchors.fill: parent; onClicked: slider.leadingClicked() }
        }

        Item {
            id: track
            anchors.left: lead.right
            anchors.leftMargin: 8
            anchors.right: trail.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height

            readonly property real fraction: slider.to > slider.from
                ? Math.max(0, Math.min(1, (slider.value - slider.from) / (slider.to - slider.from))) : 0

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 5
                radius: height / 2
                color: Qt.rgba(1, 1, 1, 0.22)
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(height, parent.width * track.fraction)
                height: 5
                radius: height / 2
                color: "white"
            }

            MouseArea {
                id: barMouse
                anchors.fill: parent
                preventStealing: true
                function set(mx) {
                    const f = Math.max(0, Math.min(1, mx / width));
                    slider.moved(slider.from + f * (slider.to - slider.from));
                }
                onPressed: mouse => set(mouse.x)
                onPositionChanged: mouse => { if (pressed) set(mouse.x) }
            }
        }

        Kirigami.Icon {
            id: trail
            anchors.right: button.visible ? button.left : parent.right
            anchors.rightMargin: button.visible ? 8 : 0
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            source: slider.trailingIcon
            isMask: true
            color: Metrics.text
        }

        Rectangle {
            id: button
            visible: !!slider.buttonIcon
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            height: 28
            radius: 14
            color: Qt.rgba(1, 1, 1, buttonMouse.containsMouse ? 0.26 : 0.16)
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 16
                height: 16
                source: slider.buttonIcon
                isMask: true
                color: Metrics.text
            }
            MouseArea {
                id: buttonMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: slider.opened()
            }
        }
    }
}
