pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Workspaces and windows, kept up to date from `niri msg -j event-stream`.
Singleton {
    id: root

    property var workspaces: []        // sorted by idx
    property var windows: ({})         // id -> window
    property var focusedWindowId: null

    readonly property var focusedWindow: focusedWindowId !== null ? (windows[focusedWindowId] ?? null) : null
    readonly property var occupied: Object.values(windows).map(w => w.workspace_id)

    function action(...args) {
        Quickshell.execDetached(["niri", "msg", "action", ...args.map(String)]);
    }

    function patchWorkspaces(fn) {
        workspaces = workspaces.map(w => Object.assign({}, w, fn(w)));
    }

    function handle(ev) {
        if (ev.WorkspacesChanged) {
            workspaces = ev.WorkspacesChanged.workspaces.slice().sort((a, b) => a.idx - b.idx);
        } else if (ev.WorkspaceActivated) {
            const { id, focused } = ev.WorkspaceActivated;
            const out = workspaces.find(w => w.id === id)?.output;
            patchWorkspaces(w => ({
                is_active: w.output === out ? w.id === id : w.is_active,
                is_focused: focused ? w.id === id : w.is_focused
            }));
        } else if (ev.WorkspaceUrgencyChanged) {
            const { id, urgent } = ev.WorkspaceUrgencyChanged;
            patchWorkspaces(w => w.id === id ? { is_urgent: urgent } : {});
        } else if (ev.WindowsChanged) {
            const m = {};
            let f = null;
            for (const w of ev.WindowsChanged.windows) {
                m[w.id] = w;
                if (w.is_focused) f = w.id;
            }
            windows = m;
            focusedWindowId = f;
        } else if (ev.WindowOpenedOrChanged) {
            const w = ev.WindowOpenedOrChanged.window;
            const m = Object.assign({}, windows);
            m[w.id] = w;
            windows = m;
            if (w.is_focused) focusedWindowId = w.id;
        } else if (ev.WindowClosed) {
            const id = ev.WindowClosed.id;
            const m = Object.assign({}, windows);
            delete m[id];
            windows = m;
            if (focusedWindowId === id) focusedWindowId = null;
        } else if (ev.WindowFocusChanged) {
            focusedWindowId = ev.WindowFocusChanged.id;
        }
    }

    Process {
        id: stream
        running: true
        command: ["niri", "msg", "-j", "event-stream"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    root.handle(JSON.parse(line));
                } catch (e) {
                    console.warn("niri event:", e);
                }
            }
        }
        // niri restarted or the stream dropped: reconnect
        onExited: retry.start()
    }

    Timer {
        id: retry
        interval: 1000
        onTriggered: stream.running = true
    }
}
