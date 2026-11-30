pragma Singleton
import QtQuick
import Quickshell

// Role colours, exactly the hex in colors.toml: theme/apply.py swaps them on every switch.
Singleton {
    readonly property color base: "#020305"
    readonly property color surface: "#0e0e0e"
    readonly property color hover: "#1b1b1b"
    readonly property color border: "#50504f"
    readonly property color divider: "#1f1f1f"
    readonly property color text: "#f0ebd8"
    readonly property color muted: "#a8a8a8"
    readonly property color dim: "#6a6a6a"
    readonly property color accent: "#b01949"
    readonly property color accentDim: "#6b1030"

    readonly property string ui: "FiraCode Nerd Font"   // UI text and glyph icons
    readonly property string display: "Inter"           // big numerals, quote, date
}
