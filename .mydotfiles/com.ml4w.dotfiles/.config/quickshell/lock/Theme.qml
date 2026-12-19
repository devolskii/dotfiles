// Colours matugen generates from the current wallpaper, with fallbacks.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var palette: {
        try {
            return JSON.parse(file.text());
        } catch (e) {
            return {};
        }
    }

    readonly property color accent: palette.primary ?? "#60cdff"
    readonly property color accentLight: palette.primary_fixed ?? "#ffffff"
    readonly property color accentText: palette.on_primary ?? "#00344a"
    readonly property color accentContainer: palette.primary_container ?? "#3a4a5c"
    readonly property color surface: palette.surface ?? "#101418"
    readonly property color panel: palette.surface_container ?? "#1c2128"
    readonly property color text: palette.on_surface ?? "#ffffff"
    readonly property color textDim: palette.on_surface_variant ?? "#cccccc"
    // Fixed: the generated error colour can be nearly identical to the accent.
    readonly property color danger: "#ff5f5f"

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/ml4w/colors/colors.json"
        blockLoading: true
        printErrors: false
    }
}
