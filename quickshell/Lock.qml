import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// Lock screen. Lock: qs ipc call lock lock
// A fresh lock is created every time (a session lock can only be used once).
Scope {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    LazyLoader {
        id: loader
        active: false

        WlSessionLock {
            id: lock
            locked: true

            property string error: ""
            property bool busy: false

            function tryUnlock(pw) {
                if (busy || pw === "") return;
                busy = true;
                error = "";
                pam.password = pw;
                if (!pam.start()) {
                    busy = false;
                    error = "couldn't start authentication";
                }
            }

            PamContext {
                id: pam
                property string password: ""
                configDirectory: "/etc/pam.d"
                config: "swaylock"

                onPamMessage: {
                    if (responseRequired) respond(password);
                }

                onCompleted: result => {
                    password = "";
                    lock.busy = false;
                    if (result === PamResult.Success) {
                        lock.locked = false;
                        Qt.callLater(() => loader.active = false);
                    } else {
                        lock.error = "wrong password";
                    }
                }
            }

            WlSessionLockSurface {
                color: Theme.desktop

                Column {
                    anchors.centerIn: parent
                    spacing: 18

                    MonoText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: Theme.strong
                        font.pixelSize: 72
                    }

                    MonoText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "dddd dd MMMM").toLowerCase()
                        color: Theme.dim
                    }

                    Item { width: 1; height: 12 }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 340
                        height: 40
                        color: Theme.surface
                        border.color: lock.error ? Theme.red : Theme.text
                        border.width: Theme.border

                        MonoText {
                            id: lockPrompt
                            x: 12
                            height: parent.height
                            text: lock.busy ? "..." : ">"
                            color: Theme.accent
                            font.bold: true
                        }

                        MonoText {
                            anchors.left: lockPrompt.right
                            anchors.leftMargin: 10
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            height: parent.height
                            clip: true
                            text: "*".repeat(pw.text.length) + (pw.activeFocus ? "_" : "")
                            color: Theme.strong
                        }

                        TextInput {
                            id: pw
                            anchors.fill: parent
                            opacity: 0
                            focus: true
                            echoMode: TextInput.Password
                            Component.onCompleted: forceActiveFocus()
                            onAccepted: {
                                lock.tryUnlock(text);
                                text = "";
                            }
                            Keys.onEscapePressed: text = ""
                        }
                    }

                    MonoText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: lock.error
                        color: Theme.red
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "lock"
        function lock(): void { loader.active = true; }
    }
}
