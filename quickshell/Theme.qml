pragma Singleton
import QtQuick
import Quickshell

// Every colour, font and size the shell uses. Change things here.
// Palette: Solarized Light, with a warmer beige for the desktop.
Singleton {
    // surfaces
    readonly property color desktop: "#e9ddb3"   // background behind windows + bar
    readonly property color surface: "#fdf6e3"   // popups, lock box (same as terminals)
    readonly property color surfaceAlt: "#eee8d5"

    // text
    readonly property color text: "#2b2420"     // warm ink black (was sepia #5c4b3c)
    readonly property color strong: "#16110e"   // titles, a step darker than text (was #3b2f26)
    readonly property color dim: "#9c8b74"      // was #93a1a1

    // accent (active workspace, selection)
    readonly property color accent: "#6c71c4"
    readonly property color accentText: "#fdf6e3"

    readonly property color red: "#dc322f"
    readonly property color orange: "#cb4b16"
    readonly property color yellow: "#b58900"
    readonly property color green: "#859900"
    readonly property color blue: "#268bd2"

    // wallpaper: path to an image ("~/..." works), or "" for the plain desktop colour
    readonly property string wallpaper: "~/.config/dotfiles/wallpaper/waterfall.jpg"
    // readonly property string wallpaper: "" // if you want the wallpaper to be plain beige

    // type
    readonly property string font: "JetBrains Mono"
    readonly property int fontSize: 14
    readonly property int fontWeight: Font.Medium   // thicker than Regular, reads darker on light bg

    // shape
    readonly property int barWidth: 46     // the bar sits on the left edge
    readonly property color barColor: "#e9ddb3"   // solid desktop beige (for see-through: #AARRGGBB, e.g. #80e9ddb3 = 50%)
    readonly property color barBlack: "#32302c"   // the other bar colour (Mod+Shift+B), avg colour of sculpture.png
    readonly property int border: 2
    readonly property int gap: 10       // keep in sync with niri's `gaps`
}
