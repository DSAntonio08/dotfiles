import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Wallpaper image behind everything, plus a picker for it (Mod+Shift+W).
// The picker lists ~/.config/dotfiles/wallpaper/. The current one (and the
// bar colours taken from it) live in Wall.qml.
Scope {
    id: root

    Process {
        id: list
        command: ["sh", "-c", 'ls -1 "$HOME/.config/dotfiles/wallpaper" | grep -iE "\\.(png|jpe?g|webp)$"']
        stdout: StdioCollector {
            onStreamFinished: picker.items = [{
                label: "none",
                detail: Wall.current === "" ? "plain beige, current" : "plain beige",
                path: "none"
            }].concat(text.split("\n").filter(f => f).map(f => ({
                label: f.replace(/\.[^.]+$/, ""),
                detail: Wall.current.endsWith("/" + f) ? "current" : "",
                path: "~/.config/dotfiles/wallpaper/" + f
            })))
        }
    }

    Picker {
        id: picker
        prompt: "wall"
        placeholder: "pick a wallpaper"
        onPicked: it => Wall.set(it.path)
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void {
            if (picker.visible) {
                picker.close();
                return;
            }
            list.running = true;
            picker.open();
        }
        function set(path: string): void { Wall.set(path); }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            visible: Wall.current !== ""

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "qs-wallpaper"
            color: Theme.desktop

            Image {
                anchors.fill: parent
                source: Wall.url
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                // screen size, known from the start (the window is 0x0 at first, which broke the first load)
                sourceSize.width: modelData.width
                sourceSize.height: modelData.height
            }
        }
    }
}
