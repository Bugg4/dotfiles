pragma Singleton

import QtQuick

// Shared sizing and fonts for the bar
QtObject {
    // These are the fonts actually installed (Inter / JetBrainsMono were falling back to them)
    readonly property string fontFamily: "Noto Sans"
    readonly property string iconFont: "NotoSansM Nerd Font Mono"
    readonly property int fontSize: 15
    readonly property int iconSize: 18
    readonly property int barHeight: 40
    readonly property int padding: 10
    readonly property int radius: 8

    // Tray items (by id) whose monochrome icons are drawn dark; recolored to Colors.text.
    // qt6ct reports no light/dark scheme, so these apps fall back to their light-theme icons.
    readonly property var monoTrayIcons: ["qBittorrent"]
}
