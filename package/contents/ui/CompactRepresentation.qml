import QtQuick
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

// The panel button. Sized and drawn like a system tray icon: a monochrome glyph at the
// tray's icon size, centred in a square cell as tall as the panel, in the text color.
MouseArea {
    id: compactRep

    readonly property bool useCustomButtonImage: Plasmoid.configuration.useCustomButtonImage
        && Plasmoid.configuration.customButtonImage.length != 0
    readonly property bool useBundledIcon: !useCustomButtonImage && Plasmoid.configuration.icon.length == 0
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    Layout.minimumWidth: vertical ? 0 : height
    Layout.maximumWidth: vertical ? Infinity : height
    Layout.minimumHeight: vertical ? width : 0
    Layout.maximumHeight: vertical ? width : Infinity

    hoverEnabled: true
    onClicked: root.useGlassPopup ? root.toggleGlass() : (root.expanded = !root.expanded)
    Component.onCompleted: root.glassAnchor = compactRep

    Kirigami.Icon {
        anchors.centerIn: parent
        // The system tray's own icon size, so the button matches its neighbours.
        width: Kirigami.Units.iconSizes.smallMedium
        height: width
        source: compactRep.useCustomButtonImage ? Plasmoid.configuration.customButtonImage
              : compactRep.useBundledIcon ? Qt.resolvedUrl("../icons/toggles.svg")
              : Plasmoid.configuration.icon
        // The bundled glyph is a single-colour mask; tint it like the tray's symbolic icons.
        isMask: compactRep.useBundledIcon
        color: Kirigami.Theme.textColor
        active: compactRep.containsMouse || root.expanded || glassPopup.visible
    }
}
