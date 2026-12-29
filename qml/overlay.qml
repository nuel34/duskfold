//@ pragma ShellId duskfold
// For desktops with layer-shell (Hyprland, Sway, KDE, ...): covers bars and other windows.
import QtQuick
import Quickshell
import Quickshell.Wayland

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData
        color: "black"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "duskfold"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Face {
            anchors.fill: parent
            settings: JSON.parse(Quickshell.env("DUSKFOLD_SETTINGS") || "{}")
            onDismissed: Qt.quit()
        }
    }
}
