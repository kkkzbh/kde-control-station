import QtQuick
import org.kde.kirigami as Kirigami

// 2x2 Now Playing: artwork, title and artist, and the transport controls.
GlassModule {
    id: media

    property string track
    property string artist
    property string artUrl
    property bool playing: false
    property bool canPrevious: false
    property bool canNext: false
    property bool canPlayPause: false

    signal previous()
    signal playPause()
    signal next()
    signal opened()

    width: Metrics.span(2)
    height: Metrics.span(2)
    radius: Metrics.largeRadius
    onClicked: opened()

    Rectangle {
        id: art
        x: 14
        y: 14
        width: 44
        height: 44
        radius: 10
        color: Qt.rgba(1, 1, 1, 0.14)
        clip: true
        Image {
            anchors.fill: parent
            source: media.artUrl
            fillMode: Image.PreserveAspectCrop
            visible: status === Image.Ready
            asynchronous: true
            sourceSize: Qt.size(88, 88)
        }
    }

    Column {
        x: 14
        anchors.top: art.bottom
        anchors.topMargin: 10
        width: parent.width - 28
        spacing: 0
        Text {
            width: parent.width
            text: media.track.length > 0 ? media.track : i18n("Not Playing")
            color: Metrics.text
            font.pixelSize: Metrics.titleSize
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            visible: text.length > 0
            text: media.artist
            color: Metrics.secondaryText
            font.pixelSize: Metrics.subtitleSize
            elide: Text.ElideRight
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        spacing: 22

        Repeater {
            model: [
                { icon: "media-skip-backward", enabled: media.canPrevious, action: () => media.previous() },
                { icon: media.playing ? "media-playback-pause" : "media-playback-start", enabled: media.canPlayPause, action: () => media.playPause() },
                { icon: "media-skip-forward", enabled: media.canNext, action: () => media.next() }
            ]
            delegate: Kirigami.Icon {
                required property var modelData
                width: 22
                height: 22
                source: modelData.icon
                isMask: true
                color: Metrics.text
                opacity: modelData.enabled ? 1 : 0.4
                MouseArea {
                    anchors.fill: parent
                    enabled: modelData.enabled
                    onClicked: modelData.action()
                }
            }
        }
    }
}
