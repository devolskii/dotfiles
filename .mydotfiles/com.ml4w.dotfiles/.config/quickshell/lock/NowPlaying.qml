import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

Rectangle {
    id: root

    // Prefer whatever is playing, then anything that has a track loaded.
    readonly property var player: {
        const all = Mpris.players.values;
        return all.find(p => p.isPlaying && p.trackTitle) ?? all.find(p => p.trackTitle) ?? null;
    }

    visible: player !== null
    implicitWidth: 420
    implicitHeight: 104
    radius: 12
    color: Qt.alpha(Theme.panel, 0.75)
    border.color: Qt.alpha(Theme.accent, 0.25)
    border.width: 1

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 14

        ClippingRectangle {
            Layout.preferredWidth: 80
            Layout.preferredHeight: 80
            radius: 8
            color: Theme.accentContainer

            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                size: 36
                color: Theme.accentLight
                path: "M12 3v10.55A4 4 0 1 0 14 17V7h4V3z"
            }

            Image {
                id: art
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                sourceSize: Qt.size(160, 160)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.player?.trackTitle ?? ""
                textFormat: Text.PlainText
                color: Theme.text
                elide: Text.ElideRight
                font { family: "Fira Sans"; pixelSize: 16; weight: Font.DemiBold }
            }
            Text {
                Layout.fillWidth: true
                text: root.player?.trackArtist || root.player?.identity || ""
                textFormat: Text.PlainText
                color: Theme.textDim
                elide: Text.ElideRight
                font { family: "Fira Sans"; pixelSize: 13 }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 12

                RoundButton {
                    implicitWidth: 36; implicitHeight: 36
                    enabled: root.player?.canGoPrevious ?? false
                    iconColor: Theme.accentLight
                    icon: "M6 6h2v12H6zM9.5 12l8.5 6V6z"
                    onClicked: root.player.previous()
                }
                RoundButton {
                    implicitWidth: 36; implicitHeight: 36
                    baseColor: Theme.accent
                    hoverColor: Theme.accentLight
                    iconColor: Theme.accentText
                    enabled: root.player?.canTogglePlaying ?? false
                    icon: root.player?.isPlaying ? "M6 5h4v14H6zM14 5h4v14h-4z" : "M8 5v14l11-7z"
                    onClicked: root.player.togglePlaying()
                }
                RoundButton {
                    implicitWidth: 36; implicitHeight: 36
                    enabled: root.player?.canGoNext ?? false
                    iconColor: Theme.accentLight
                    icon: "M6 18l8.5-6L6 6zM16 6h2v12h-2z"
                    onClicked: root.player.next()
                }
            }
        }
    }
}
