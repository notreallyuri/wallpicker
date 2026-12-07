// Session capabilities; KDE virtual desktop/activity wallpapers are not supported yet.
pragma Singleton
import Quickshell

Singleton {
    readonly property bool hyprland: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
    readonly property bool workspaceWallpapers: hyprland
}
