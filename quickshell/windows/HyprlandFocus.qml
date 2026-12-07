// Optional adapter, loaded only inside a Hyprland session.
import QtQuick
import Quickshell.Hyprland

QtObject {
    readonly property string monitorName: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
}
