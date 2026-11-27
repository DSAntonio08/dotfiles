pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The current wallpaper, and bar colours taken from it.
// Picking happens in Wallpaper.qml (Mod+Shift+W); the choice is saved in
// ~/.local/state/qs-wallpaper. No wallpaper = the plain colours from Theme.qml.
Singleton {
    id: root

    property string picked: ""
    // "none" = picked plain beige on purpose (so it doesn't fall back to Theme.wallpaper)
    readonly property string current: picked === "none" ? "" : (picked || Theme.wallpaper || "")
    readonly property string url: current ? "file://" + current.replace(/^~/, Quickshell.env("HOME")) : ""
    readonly property string stateFile: Quickshell.env("HOME") + "/.local/state/qs-wallpaper"

    // Mod+Shift+B: bar in the wallpaper's colour, or plain beige. saved in ~/.local/state/qs-barmode
    property bool matchBar: true
    readonly property string barModeFile: Quickshell.env("HOME") + "/.local/state/qs-barmode"

    function toggleBar() {
        matchBar = !matchBar;
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1"', "sh", barModeFile, matchBar ? "match" : "beige"]);
    }

    function set(path) {
        picked = path;
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1"', "sh", stateFile, path]);
    }

    // last pick, survives restarts
    FileView {
        path: root.stateFile
        printErrors: false
        onLoaded: root.picked = text().trim()
    }

    FileView {
        path: root.barModeFile
        printErrors: false
        onLoaded: root.matchBar = text().trim() !== "beige"
    }

    IpcHandler {
        target: "bar"
        function toggle(): void { root.toggleBar(); }
    }

    // average colour of the wallpaper (depth 0 = one colour)
    ColorQuantizer {
        id: quantizer
        source: root.url
        depth: 0
        rescaleSize: 64
    }

    readonly property bool hasColor: matchBar && url !== "" && quantizer.colors.length > 0
    readonly property color bar: hasColor ? quantizer.colors[0] : Theme.barColor
    readonly property bool dark: 0.2126 * bar.r + 0.7152 * bar.g + 0.0722 * bar.b < 0.5

    // text on the bar: cream on dark wallpapers, ink black on light ones
    readonly property color strong: dark ? Theme.surface : Theme.strong
    readonly property color text: dark ? Theme.surfaceAlt : Theme.text
    readonly property color dim: dark ? Qt.rgba(Theme.surfaceAlt.r, Theme.surfaceAlt.g, Theme.surfaceAlt.b, 0.6) : Theme.dim
}
