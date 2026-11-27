import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history (cliphist). Toggle: qs ipc call clipboard toggle
// The history itself is recorded by the wl-paste watchers niri starts.
Scope {
    Process {
        id: list
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: picker.items = text.split("\n").filter(l => l).map(l => {
                const body = l.slice(l.indexOf("\t") + 1);
                return { label: body.replace(/\s+/g, " "), search: body, raw: l };
            })
        }
    }

    Picker {
        id: picker
        prompt: "clip"
        placeholder: "type to search history"
        onPicked: it => Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", it.raw])
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void {
            if (picker.visible) {
                picker.close();
                return;
            }
            picker.items = [];
            list.running = true;
            picker.open();
        }
    }
}
