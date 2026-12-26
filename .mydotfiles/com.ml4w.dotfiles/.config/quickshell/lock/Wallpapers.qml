// The wallpaper each monitor is showing, from awww. Shared by all monitors.
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    // False until awww has answered, so no surface flashes the wrong image.
    property bool ready: false
    property var images: ({}) // monitor name -> image path

    // Falls back to the last wallpaper set, e.g. if awww is not running.
    function pathFor(monitor) {
        return ready ? (images[monitor] ?? lastSet.text().trim()) : "";
    }

    FileView {
        id: lastSet
        path: Quickshell.env("HOME") + "/.cache/ml4w/hyprland-dotfiles/current_wallpaper"
        blockLoading: true
        printErrors: false
    }

    Process {
        running: true
        command: ["timeout", "2", "awww", "query", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                try {
                    for (const outputs of Object.values(JSON.parse(text)))
                        for (const o of outputs)
                            if (o.displaying?.image)
                                found[o.name] = o.displaying.image;
                } catch (e) {
                    console.warn("Could not read wallpapers from awww:", e);
                }
                root.images = found;
                root.ready = true;
            }
        }
    }
}
