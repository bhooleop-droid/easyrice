import Quickshell
import QtQuick
import QtQuick.Controls
import EasyRiceHelper
import "../services"
import "../animations"

PanelWindow {
    id: barWindow
    
    // Properties passed from variants
    screen: null
    
    // Anchors & Layout
    anchors {
        top: true
        left: true
        right: true
    }
    
    // Read spacing and padding dynamically with monitor overrides
    property int paddingVal: ConfigService.getVal("barPadding", screen ? screen.name : "")
    property int heightVal: ConfigService.getVal("barHeight", screen ? screen.name : "")
    property int radiusVal: ConfigService.getVal("cornerRadius", screen ? screen.name : "")
    property int widgetRadiusVal: ConfigService.getVal("widgetRadius", screen ? screen.name : "")
    property int spacingVal: ConfigService.getVal("barSpacing", screen ? screen.name : "")

    // Set height and margins to float the bar
    implicitHeight: heightVal + (paddingVal * 2)
    color: "transparent"

    // C++ Utils Instance
    EasyRiceUtils {
        id: utils
    }

    // Outer wrapper for margins
    Item {
        anchors.fill: parent
        anchors.margins: barWindow.paddingVal

        // Bar background card (glassmorphism look)
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(
                parseInt(ConfigService.colors.background.substring(1,3), 16)/255,
                parseInt(ConfigService.colors.background.substring(3,5), 16)/255,
                parseInt(ConfigService.colors.background.substring(5,7), 16)/255,
                0.85
            )
            radius: barWindow.radiusVal
            border.color: ConfigService.colors.border
            border.width: 1

            // Horizontal Layout
            Item {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16

                // LEFT: Logo & Workspaces
                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: barWindow.spacingVal

                    // Search Launcher Button
                    Button {
                        flat: true
                        background: Rectangle {
                            color: hovered ? ConfigService.colors.primaryContainer : "transparent"
                            radius: barWindow.widgetRadiusVal
                        }
                        contentItem: Text {
                            text: "🌌"
                            font.pixelSize: 14
                            color: ConfigService.colors.primary
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: {
                            DrawersService.toggleLauncher();
                        }
                    }

                    // Workspaces Dots
                    Row {
                        spacing: 8
                        anchors.verticalCenter: parent.verticalCenter

                        Repeater {
                            model: 9 // 9 Workspaces
                            delegate: Rectangle {
                                id: wsDot
                                var wsId = index + 1
                                var isActive = (HyprlandService.activeWorkspace === wsId)
                                var hasWindows = (HyprlandService.activeWorkspaces.indexOf(wsId) !== -1)

                                height: 8
                                width: isActive ? 24 : 8
                                radius: 4
                                color: isActive ? ConfigService.colors.primary : 
                                       hasWindows ? ConfigService.colors.secondary : "#475569"

                                Behavior on width {
                                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                                }
                                Behavior on color {
                                    ColorAnimation { duration: 150 }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        HyprlandService.changeWorkspace(wsId);
                                    }
                                }
                            }
                        }
                    }
                }

                // CENTER: Date & Time Clock
                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        id: clockText
                        color: ConfigService.colors.onSurface
                        font.family: ConfigService.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        
                        Timer {
                            interval: 1000
                            running: true
                            repeat: true
                            triggeredOnStart: true
                            onTriggered: {
                                var date = new Date();
                                clockText.text = date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) + 
                                                 "  |  " + date.toLocaleDateString([], { weekday: 'short', month: 'short', day: 'numeric' });
                            }
                        }
                    }
                }

                // RIGHT: System widgets (Volume, Battery, Network, Toggles)
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: barWindow.spacingVal

                    // Volume Quick Level
                    Row {
                        spacing: 4
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            text: AudioService.muted ? "🔇" : "🔊"
                            font.pixelSize: 12
                            verticalAlignment: Text.AlignVCenter
                            color: ConfigService.colors.primary

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: AudioService.toggleMute()
                            }
                        }

                        Text {
                            text: Math.round(AudioService.volume * 100) + "%"
                            color: ConfigService.colors.onSurface
                            font.family: ConfigService.fontFamily
                            font.pixelSize: 12
                        }
                    }

                    // Battery percentage status
                    Row {
                        id: batteryRow
                        spacing: 4
                        anchors.verticalCenter: parent.verticalCenter
                        visible: false // Shown dynamically if battery exists

                        property string batCap: "100"
                        property string batStatus: "Discharging"

                        Text {
                            text: batteryRow.batStatus.indexOf("Charging") !== -1 ? "⚡" : "🔋"
                            font.pixelSize: 12
                            color: ConfigService.colors.success
                        }

                        Text {
                            text: batteryRow.batCap + "%"
                            color: ConfigService.colors.onSurface
                            font.family: ConfigService.fontFamily
                            font.pixelSize: 12
                        }

                        Timer {
                            interval: 5000
                            running: true
                            repeat: true
                            triggeredOnStart: true
                            onTriggered: {
                                var pathBase = "/sys/class/power_supply/BAT0";
                                if (utils.fileExists(pathBase + "/capacity")) {
                                    batteryRow.visible = true;
                                    batteryRow.batCap = utils.readTextFile(pathBase + "/capacity").trim();
                                    batteryRow.batStatus = utils.readTextFile(pathBase + "/status").trim();
                                } else {
                                    batteryRow.visible = false;
                                }
                            }
                        }
                    }

                    // Network Indicator
                    Text {
                        id: wifiText
                        text: "📶"
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                        color: wifiText.connected ? ConfigService.colors.primary : "#ef4444"

                        property bool connected: true

                        Timer {
                            interval: 8000
                            running: true
                            repeat: true
                            triggeredOnStart: true
                            onTriggered: {
                                var wlanPath = "/sys/class/net/wlan0/operstate";
                                var ethPath = "/sys/class/net/eth0/operstate";
                                var isUp = false;

                                if (utils.fileExists(wlanPath)) {
                                    isUp = utils.readTextFile(wlanPath).trim() === "up";
                                } else if (utils.fileExists(ethPath)) {
                                    isUp = utils.readTextFile(ethPath).trim() === "up";
                                } else {
                                    isUp = true; // Mock/fallback
                                }
                                wifiText.connected = isUp;
                            }
                        }
                    }

                    // Dashboard toggle button
                    Button {
                        flat: true
                        anchors.verticalCenter: parent.verticalCenter
                        background: Rectangle {
                            color: DrawersService.dashboardOpen ? ConfigService.colors.primaryContainer : "transparent"
                            radius: barWindow.widgetRadiusVal
                        }
                        contentItem: Text {
                            text: "🎵"
                            font.pixelSize: 12
                            color: ConfigService.colors.primary
                        }
                        onClicked: {
                            DrawersService.toggleDashboard();
                        }
                    }

                    // Notification toggle button
                    Button {
                        flat: true
                        anchors.verticalCenter: parent.verticalCenter
                        background: Rectangle {
                            color: DrawersService.notificationsOpen ? ConfigService.colors.primaryContainer : "transparent"
                            radius: barWindow.widgetRadiusVal
                        }
                        contentItem: Text {
                            text: "🔔"
                            font.pixelSize: 12
                            color: ConfigService.colors.primary
                        }
                        onClicked: {
                            DrawersService.toggleNotifications();
                        }
                    }
                }
            }
        }
    }
}
