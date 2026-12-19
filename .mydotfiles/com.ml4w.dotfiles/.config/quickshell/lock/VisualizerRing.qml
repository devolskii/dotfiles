// Bars radiating from a circle, mirrored left/right with the bass at the bottom.
import QtQuick

Item {
    id: root
    required property AudioLevels audio
    property real innerRadius
    property real barWidth: 5
    property color color: "white"

    readonly property real maxLength: width / 2 - innerRadius
    readonly property int bars: audio.count * 2

    Repeater {
        model: root.bars

        Item {
            id: spoke
            required property int index
            readonly property int band: index < root.audio.count ? index : root.bars - 1 - index
            readonly property real level: Math.min(1, root.audio.levels[band] ?? 0)

            x: root.width / 2
            y: root.height / 2
            // Half a step of offset keeps the two halves symmetrical.
            rotation: (index + 0.5) * 360 / root.bars

            Rectangle {
                x: -width / 2
                y: root.innerRadius
                width: root.barWidth
                height: width + spoke.level * (root.maxLength - width)
                radius: width / 2
                color: root.color
                antialiasing: true
                opacity: root.audio.active ? 1 : 0.35
                Behavior on opacity { NumberAnimation { duration: 400 } }
                Behavior on height { NumberAnimation { duration: 60 } }
            }
        }
    }
}
