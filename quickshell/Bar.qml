import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import Quickshell.Wayland

// Vertical bar on the left edge:
//   workspaces (top) / window title, rotated (middle) / tray, cpu, mem, vol, clock (bottom)
Scope {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink

    PwObjectTracker {
        objects: [root.sink]
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // a small "label / value" pair for the stats at the bottom
    component Stat: Item {
        id: stat
        property string label
        property string value
        property color valueColor: Wall.text
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: statCol.implicitWidth
        implicitHeight: statCol.implicitHeight

        Column {
            id: statCol
            anchors.centerIn: parent
            spacing: 0

            MonoText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: stat.label
                color: Wall.dim
                font.pixelSize: Theme.fontSize - 3
            }
            MonoText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: stat.value
                color: stat.valueColor
                font.pixelSize: Theme.fontSize - 1
            }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData

            anchors {
                top: true
                bottom: true
                left: true
            }
            implicitWidth: Theme.barWidth
            color: Wall.bar
            WlrLayershell.namespace: "qs-bar"

            ColumnLayout {
                anchors.fill: parent
                anchors.bottomMargin: 12
                spacing: 0

                // workspaces
                Repeater {
                    model: Niri.workspaces.filter(w => w.output === bar.modelData.name)

                    delegate: Rectangle {
                        id: ws
                        required property var modelData
                        readonly property bool active: modelData.is_active
                        readonly property bool occupied: Niri.occupied.includes(modelData.id)

                        Layout.fillWidth: true
                        implicitHeight: 32
                        color: active ? Theme.accent : "transparent"

                        MonoText {
                            id: wsLabel
                            anchors.centerIn: parent
                            text: ws.modelData.name ?? ws.modelData.idx
                            color: ws.active ? Theme.accentText : ws.occupied ? Wall.text : Wall.dim
                        }

                        // dwm's "this tag has windows" square
                        Rectangle {
                            visible: ws.occupied
                            x: 4
                            y: 4
                            width: 4
                            height: 4
                            color: wsLabel.color
                        }

                        Rectangle {
                            visible: ws.modelData.is_urgent
                            width: 3
                            height: parent.height
                            color: Theme.red
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: Niri.action("focus-workspace", ws.modelData.idx)
                        }
                    }
                }

                // focused window title, reading top to bottom
                Item {
                    id: titleBox
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    MonoText {
                        anchors.centerIn: parent
                        width: Math.max(0, titleBox.height - 32)
                        rotation: 90
                        elide: Text.ElideRight
                        color: Wall.strong
                        text: Niri.focusedWindow?.title ?? ""
                    }
                }

                // tray
                ColumnLayout {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: SystemTray.items.values.length > 0 ? 16 : 0
                    spacing: 10

                    Repeater {
                        model: SystemTray.items

                        delegate: MouseArea {
                            id: trayItem
                            required property SystemTrayItem modelData
                            implicitWidth: 18
                            implicitHeight: 18
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                            onClicked: mouse => {
                                if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
                                    modelData.activate();
                                } else if (mouse.button === Qt.MiddleButton) {
                                    modelData.secondaryActivate();
                                } else if (modelData.hasMenu) {
                                    const p = mapToItem(null, 0, 0);
                                    modelData.display(bar, bar.implicitWidth, p.y);
                                }
                            }

                            IconImage {
                                anchors.fill: parent
                                source: trayItem.modelData.icon
                            }
                        }
                    }
                }

                // stats
                ColumnLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10

                    Stat {
                        label: "cpu"
                        value: Sys.cpu + "%"
                    }

                    Stat {
                        label: "mem"
                        value: Sys.mem + "%"
                    }

                    Stat {
                        id: vol
                        readonly property var audio: root.sink?.audio ?? null
                        label: "vol"
                        value: audio ? (audio.muted ? "mute" : Math.round(audio.volume * 100)) : "-"

                        MouseArea {
                            anchors.fill: parent
                            onClicked: if (vol.audio) vol.audio.muted = !vol.audio.muted
                            onWheel: wheel => {
                                const a = vol.audio;
                                if (!a) return;
                                a.volume = Math.max(0, Math.min(1, a.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)));
                            }
                        }
                    }

                    // clock: hour over minutes, then day and month
                    Column {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 6
                        spacing: 0

                        MonoText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatDateTime(clock.date, "HH")
                            color: Wall.strong
                            font.bold: true
                        }
                        MonoText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatDateTime(clock.date, "mm")
                            color: Wall.strong
                            font.bold: true
                        }
                        MonoText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            topPadding: 4
                            text: Qt.formatDateTime(clock.date, "dd")
                            color: Wall.dim
                            font.pixelSize: Theme.fontSize - 3
                        }
                        MonoText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatDateTime(clock.date, "MMM").toLowerCase()
                            color: Wall.dim
                            font.pixelSize: Theme.fontSize - 3
                        }
                    }
                }
            }
        }
    }
}
