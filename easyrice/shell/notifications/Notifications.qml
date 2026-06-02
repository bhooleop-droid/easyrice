import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Controls
import "../services"
import "../animations"

FloatingWindow {
    id: notifWindow
    
    screen: null

    // Layout dimensions (Right-side drawer)
    width: ConfigService.getVal("notifWidth", screen ? screen.name : "")
    height: screen ? (screen.height - ConfigService.getVal("barHeight", screen.name) - (ConfigService.getVal("barPadding", screen.name) * 3)) : 600
    
    // Position: right side below status bar
    x: screen ? (screen.x + screen.width - width - ConfigService.getVal("barPadding", screen.name)) : 0
    y: screen ? (screen.y + ConfigService.getVal("barHeight", screen.name) + (ConfigService.getVal("barPadding", screen.name) * 2)) : 0

    visible: DrawersService.notificationsOpen || slideAnim.running
    color: "transparent"

    // ListModel to store notifications dynamically
    ListModel {
        id: notifModel
    }

    // Native Quickshell Notification D-Bus Server
    NotificationServer {
        id: notifServer

        onNotification: (notification) => {
            // Keep track of the notification in our model
            notification.tracked = true;

            // Insert at the top of the list
            notifModel.insert(0, {
                "notifObject": notification,
                "summary": notification.summary,
                "body": notification.body,
                "appName": notification.appName,
                "timestamp": new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
            });

            // Automatically open notification drawer for brief popup if desired,
            // or just log it in the tray. We'll add it to the tray and let the user see it.
        }
    }

    // Slide in from right animation
    SlideIn {
        id: slideAnim
        running: DrawersService.notificationsOpen
        direction: "Right"
        offset: 80
        anchors.fill: parent

        // Main Panel Card (glassmorphism)
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(
                parseInt(ConfigService.colors.background.substring(1,3), 16)/255,
                parseInt(ConfigService.colors.background.substring(3,5), 16)/255,
                parseInt(ConfigService.colors.background.substring(5,7), 16)/255,
                0.90
            )
            radius: ConfigService.getVal("panelRadius", screen ? screen.name : "")
            border.color: ConfigService.colors.border
            border.width: 1

            // Column layout
            Column {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 16

                // Drawer Header
                Item {
                    width: parent.width
                    height: 30

                    Text {
                        text: "NOTIFICATIONS"
                        font.family: ConfigService.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        color: ConfigService.colors.primary
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    // Clear All Button
                    Button {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        flat: true
                        visible: notifModel.count > 0

                        background: Rectangle {
                            color: clearHover.hovered ? ConfigService.colors.primaryContainer : "transparent"
                            radius: 6
                        }

                        contentItem: Text {
                            text: "Clear All"
                            font.family: ConfigService.fontFamily
                            font.pixelSize: 11
                            color: ConfigService.colors.primary
                        }

                        HoverHandler {
                            id: clearHover
                        }

                        onClicked: {
                            // Dismiss all notifications objects
                            for (var i = 0; i < notifModel.count; i++) {
                                var nObj = notifModel.get(i).notifObject;
                                if (nObj) nObj.close();
                            }
                            notifModel.clear();
                        }
                    }
                }

                // Divider line
                Rectangle {
                    width: parent.width
                    height: 1
                    color: ConfigService.colors.border
                }

                // Placeholder for empty notifications
                Text {
                    text: "No active notifications"
                    font.family: ConfigService.fontFamily
                    font.pixelSize: 12
                    color: ConfigService.colors.onSurfaceVariant
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: notifModel.count === 0
                    y: 100
                }

                // Notification Items List
                ListView {
                    width: parent.width
                    height: parent.height - 70
                    spacing: 10
                    model: notifModel
                    clip: true

                    delegate: Rectangle {
                        width: parent.width
                        height: Math.max(76, notifTextColumn.height + 24)
                        color: ConfigService.colors.surface
                        radius: ConfigService.getVal("widgetRadius", screen ? screen.name : "")
                        border.color: ConfigService.colors.border
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 12

                            // Left Accent Indicator
                            Rectangle {
                                width: 4
                                height: parent.height
                                radius: 2
                                color: ConfigService.colors.primary
                            }

                            // Texts Column
                            Column {
                                id: notifTextColumn
                                width: parent.width - 40
                                spacing: 4

                                Row {
                                    width: parent.width

                                    Text {
                                        text: model.appName ? model.appName.toUpperCase() : "SYSTEM"
                                        font.family: ConfigService.fontFamily
                                        font.pixelSize: 9
                                        font.bold: true
                                        color: ConfigService.colors.primary
                                    }

                                    Text {
                                        text: model.timestamp
                                        font.family: ConfigService.fontFamily
                                        font.pixelSize: 9
                                        color: ConfigService.colors.onSurfaceVariant
                                        anchors.right: parent.right
                                    }
                                }

                                Text {
                                    text: model.summary
                                    font.family: ConfigService.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: ConfigService.colors.onSurface
                                    elide: Text.ElideRight
                                    width: parent.width
                                }

                                Text {
                                    text: model.body
                                    font.family: ConfigService.fontFamily
                                    font.pixelSize: 11
                                    color: ConfigService.colors.onSurfaceVariant
                                    wrapMode: Text.Wrap
                                    width: parent.width
                                    maximumLineCount: 3
                                }
                            }
                        }

                        // Close Button (Hover to see)
                        Button {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 4
                            width: 20
                            height: 20
                            flat: true

                            background: Rectangle {
                                color: dismissHover.hovered ? "#ef4444" : "transparent"
                                radius: 10
                            }

                            contentItem: Text {
                                text: "×"
                                font.pixelSize: 14
                                color: dismissHover.hovered ? "#ffffff" : ConfigService.colors.onSurfaceVariant
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            HoverHandler {
                                id: dismissHover
                            }

                            onClicked: {
                                var nObj = model.notifObject;
                                if (nObj) nObj.close();
                                notifModel.remove(index);
                            }
                        }
                    }
                }
            }
        }
    }
}
