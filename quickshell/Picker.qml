import QtQuick
import Quickshell
import Quickshell.Wayland

// A dmenu-like list with a search line. Used by the launcher and the clipboard.
// items: [{ label, detail?, search? }, ...]
PanelWindow {
    id: root

    property string prompt: "run"
    property var items: []
    property int rows: 10
    property string placeholder: ""

    signal picked(var item)
    signal pickedText(string text)  // Enter with nothing matching

    property string query: ""
    property int sel: 0
    property int top: 0
    readonly property var shown: filter(items, query)

    function filter(list, q) {
        q = q.trim().toLowerCase();
        if (!q) return list;
        const scored = [];
        list.forEach((it, i) => {
            const s = (it.search ?? it.label).toLowerCase();
            const at = s.indexOf(q);
            let score = 0;
            if (at === 0) score = 3;
            else if (at > 0) score = 2;
            else {
                let j = 0;
                for (const c of s) if (c === q[j]) j++;
                if (j === q.length) score = 1;
            }
            if (score > 0) scored.push({ it, i, score });
        });
        scored.sort((a, b) => b.score - a.score || a.i - b.i);
        return scored.map(x => x.it);
    }

    function open() {
        input.text = "";
        sel = 0;
        top = 0;
        visible = true;
        input.forceActiveFocus();
    }
    function close() { visible = false; }
    function toggle() { visible ? close() : open(); }

    function move(d) {
        if (shown.length === 0) return;
        sel = (sel + d + shown.length) % shown.length;
        if (sel < top) top = sel;
        if (sel >= top + rows) top = sel - rows + 1;
    }

    function accept(i) {
        const it = shown[i];
        const q = input.text;
        close();
        if (it) picked(it);
        else if (q.trim()) pickedText(q);
    }

    visible: false
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-picker"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // click outside closes
    MouseArea {
        anchors.fill: parent
        onClicked: root.close()
    }

    Rectangle {
        id: box
        anchors.horizontalCenter: parent.horizontalCenter
        // centred on its full size (search line + all rows), so it doesn't jump while filtering
        y: Math.round((parent.height - (36 + root.rows * 30 + 2 * Theme.border)) / 2)
        width: 680
        height: col.implicitHeight + 2 * Theme.border
        color: Theme.surface
        border.color: Theme.text
        border.width: Theme.border

        MouseArea {
            anchors.fill: parent
        }

        Column {
            id: col
            x: Theme.border
            y: Theme.border
            width: parent.width - 2 * Theme.border

            // search line
            Rectangle {
                width: parent.width
                height: 36
                color: Theme.surfaceAlt

                MonoText {
                    id: promptText
                    x: 12
                    height: parent.height
                    text: root.prompt + " >"
                    color: Theme.accent
                    font.bold: true
                }

                TextInput {
                    id: input
                    anchors.left: promptText.right
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.strong
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentText
                    font.family: Theme.font
                    font.weight: Theme.fontWeight
                    font.pixelSize: Theme.fontSize
                    clip: true

                    onTextChanged: {
                        root.query = text;
                        root.sel = 0;
                        root.top = 0;
                    }

                    Keys.onPressed: e => {
                        if (e.key === Qt.Key_Escape) root.close();
                        else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab || (e.key === Qt.Key_J && e.modifiers & Qt.ControlModifier)) root.move(1);
                        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab || (e.key === Qt.Key_K && e.modifiers & Qt.ControlModifier)) root.move(-1);
                        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.accept(root.sel);
                        else return;
                        e.accepted = true;
                    }

                    MonoText {
                        visible: !input.text
                        text: root.placeholder
                        color: Theme.dim
                        height: parent.height
                    }
                }
            }

            Repeater {
                model: root.shown.slice(root.top, root.top + root.rows)

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool selected: root.top + index === root.sel

                    width: col.width
                    height: 30
                    color: selected ? Theme.accent : "transparent"

                    MonoText {
                        x: 12
                        width: parent.width - 24 - (detail.text ? detail.implicitWidth + 16 : 0)
                        height: parent.height
                        elide: Text.ElideRight
                        text: row.modelData.label
                        color: row.selected ? Theme.accentText : Theme.text
                    }

                    MonoText {
                        id: detail
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        height: parent.height
                        text: row.modelData.detail ?? ""
                        color: row.selected ? Theme.accentText : Theme.dim
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: root.sel = root.top + row.index
                        onClicked: root.accept(root.top + row.index)
                        onWheel: wheel => root.move(wheel.angleDelta.y > 0 ? -1 : 1)
                    }
                }
            }

            MonoText {
                visible: root.shown.length === 0
                x: 12
                height: 30
                text: root.query.trim() ? "no matches, enter runs it as a command" : "nothing here"
                color: Theme.dim
            }
        }
    }
}
