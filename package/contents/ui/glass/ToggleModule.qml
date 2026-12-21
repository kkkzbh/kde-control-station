import QtQuick
import org.kde.kirigami as Kirigami

// A 2x1 control (Wi-Fi, Bluetooth, Focus): a circle that switches the feature on and
// off, then a title and a status line. Clicking anywhere else opens its detail page.
GlassModule {
    id: toggle

    property string title
    property string subtitle
    property var icon
    property bool checked: false
    // False when the circle has nothing to switch (e.g. a wired-only network).
    property bool toggleable: true

    signal toggled()
    signal opened()

    width: Metrics.span(2)
    height: Metrics.cell
    onClicked: opened()

    Rectangle {
        id: circle
        x: (parent.height - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: Metrics.toggleCircle
        height: width
        radius: width / 2
        color: toggle.checked ? "white" : Qt.rgba(1, 1, 1, circleMouse.containsMouse ? 0.24 : 0.16)
        Behavior on color { ColorAnimation { duration: 150 } }

        Kirigami.Icon {
            anchors.centerIn: parent
            width: 18
            height: 18
            source: toggle.icon
            isMask: true
            color: toggle.checked ? Metrics.accent : Metrics.text
        }

        MouseArea {
            id: circleMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: toggle.toggleable ? toggle.toggled() : toggle.opened()
        }
    }

    Column {
        anchors.left: circle.right
        anchors.leftMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Text {
            width: parent.width
            text: toggle.title
            color: Metrics.text
            font.pixelSize: Metrics.titleSize
            font.weight: Font.DemiBold
            // Long titles wrap, as "AirDrop / Contacts Only" does on macOS.
            wrapMode: Text.Wrap
            maximumLineCount: subtitleText.visible ? 1 : 2
            elide: Text.ElideRight
            lineHeight: 0.95
        }
        Text {
            id: subtitleText
            width: parent.width
            visible: text.length > 0
            // Status lines may list several connections; show the first.
            text: toggle.subtitle.split("\n")[0]
            maximumLineCount: 1
            color: Metrics.secondaryText
            font.pixelSize: Metrics.subtitleSize
            elide: Text.ElideRight
        }
    }
}
