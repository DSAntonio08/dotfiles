import QtQuick
import Quickshell
import Quickshell.Io

// App launcher. Toggle: qs ipc call launcher toggle
Scope {
    Picker {
        id: picker
        prompt: "run"
        placeholder: "type to search apps"
        items: DesktopEntries.applications.values
            .filter(e => !e.noDisplay)
            .map(e => ({
                label: e.name,
                detail: (e.genericName || "").toLowerCase(),
                search: [e.name, e.genericName, (e.keywords || []).join(" "), e.id].join(" "),
                entry: e
            }))
            .sort((a, b) => a.label.localeCompare(b.label))

        onPicked: it => it.entry.execute()
        onPickedText: text => Quickshell.execDetached(["sh", "-c", text])
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { picker.toggle(); }
    }
}
