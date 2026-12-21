import QtQuick

// A small glass capsule with a label ("Edit Controls").
GlassModule {
    id: pill
    property string text

    width: label.implicitWidth + 28
    height: 28
    tint: 0.12

    Text {
        id: label
        anchors.centerIn: parent
        text: pill.text
        color: Metrics.text
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
}
