import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// A 1x1 round control. When `checked`, the glass fills white and the glyph turns
// blue, as macOS shows an active single control.
GlassModule {
    id: round

    property var icon
    property bool checked: false
    property string toolTip

    width: Metrics.cell
    height: Metrics.cell

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: width / 2
        color: "white"
        opacity: round.checked ? 0.92 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: 24
        height: 24
        source: round.icon
        isMask: true
        color: round.checked ? Metrics.accent : Metrics.text
    }

    QQC2.ToolTip.visible: round.hovered && round.toolTip.length > 0
    QQC2.ToolTip.text: round.toolTip
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
}
