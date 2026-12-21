pragma Singleton
import QtQuick

// Geometry and type of the macOS 27 Control Center, measured on its screenshots
// (512pixels.net macOS 27 library) at 1x: a 4-column grid of 62 px cells with 12 px
// gaps, so the whole grid is 284 px wide.
QtObject {
    readonly property int cell: 62
    readonly property int gap: 12
    readonly property int columns: 4
    readonly property int gridWidth: columns * cell + (columns - 1) * gap
    readonly property int sliderHeight: 62
    readonly property int largeRadius: 26      // 2x2 modules, sliders and pages
    readonly property int popupMargin: 10      // room around the grid for rims and shadows

    readonly property int titleSize: 12
    readonly property int subtitleSize: 11
    readonly property int toggleCircle: 36
    readonly property color text: "white"
    readonly property color secondaryText: Qt.rgba(1, 1, 1, 0.72)
    // macOS system blue: the glyph colour of a switched-on control.
    readonly property color accent: "#0a84ff"

    function pos(n) { return n * (cell + gap) }
    function span(n) { return n * cell + (n - 1) * gap }
}
