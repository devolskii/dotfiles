// Live audio band levels (0..1, bass first) from cava, shared by all monitors.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Scope {
    id: root

    readonly property int count: 32 // matches "bars" in cava.conf
    readonly property bool active: Mpris.players.values.some(p => p.isPlaying)
    property var levels: []

    onActiveChanged: if (!active) levels = []

    Process {
        // Only runs while something is playing. Without cava the ring stays idle.
        running: root.active
        command: ["cava", "-p", Quickshell.shellPath("cava.conf")]
        stdout: SplitParser {
            onRead: line => {
                if (root.active)
                    root.levels = line.split(";", root.count).map(v => Number(v) / 1000);
            }
        }
    }
}
