import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

// Notification daemon + popups in the top-right corner. Click a popup to dismiss it.
Scope {
    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        onNotification: n => n.tracked = true
    }

    PanelWindow {
        anchors {
            top: true
            right: true
        }
        margins {
            top: Theme.gap
            right: Theme.gap
        }
        exclusiveZone: 0
        implicitWidth: 400
        implicitHeight: Math.max(1, col.implicitHeight)
        visible: server.trackedNotifications.values.length > 0
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-notifications"

        Column {
            id: col
            width: parent.width
            spacing: 8

            Repeater {
                model: server.trackedNotifications

                delegate: Rectangle {
                    id: card
                    required property Notification modelData
                    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical

                    width: col.width
                    height: inner.implicitHeight + 24
                    color: Theme.surface
                    border.color: critical ? Theme.red : Theme.text
                    border.width: Theme.border

                    MouseArea {
                        anchors.fill: parent
                        onClicked: card.modelData.dismiss()
                    }

                    Timer {
                        running: !card.critical
                        interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout * 1000 : 6000
                        onTriggered: card.modelData.expire()
                    }

                    Column {
                        id: inner
                        x: 12
                        y: 12
                        width: parent.width - 24
                        spacing: 4

                        MonoText {
                            width: parent.width
                            elide: Text.ElideRight
                            text: (card.modelData.appName || "notification").toLowerCase()
                            color: card.critical ? Theme.red : Theme.dim
                            font.pixelSize: Theme.fontSize - 2
                        }

                        MonoText {
                            width: parent.width
                            wrapMode: Text.Wrap
                            text: card.modelData.summary
                            color: Theme.strong
                            font.bold: true
                        }

                        MonoText {
                            width: parent.width
                            visible: text !== ""
                            wrapMode: Text.Wrap
                            maximumLineCount: 6
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            text: card.modelData.body
                        }

                        Row {
                            spacing: 12
                            visible: card.modelData.actions.length > 0

                            Repeater {
                                model: card.modelData.actions

                                delegate: MonoText {
                                    required property NotificationAction modelData
                                    text: "[" + modelData.text.toLowerCase() + "]"
                                    color: Theme.accent

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: parent.modelData.invoke()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
