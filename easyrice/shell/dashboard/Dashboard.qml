import Quickshell
import QtQuick
import QtQuick.Controls
import EasyRiceHelper
import "../services"
import "../animations"

FloatingWindow {
    id: dashboardWindow

    screen: null

    // Layout dimensions (Right-side drawer)
    width: 360
    height: screen ? (screen.height - ConfigService.getVal("barHeight", screen.name) - (ConfigService.getVal("barPadding", screen.name) * 3)) : 600
    
    // Position: right side below status bar
    x: screen ? (screen.x + screen.width - width - ConfigService.getVal("barPadding", screen.name)) : 0
    y: screen ? (screen.y + ConfigService.getVal("barHeight", screen.name) + (ConfigService.getVal("barPadding", screen.name) * 2)) : 0

    visible: DrawersService.dashboardOpen || bounceAnim.running
    color: "transparent"

    EasyRiceUtils {
        id: utils
    }

    // MPRIS Media states
    property string songTitle: "No media playing"
    property string songArtist: "Unknown Artist"
    property string playbackStatus: "Stopped"

    // Brightness state
    property real brightnessLevel: 0.5

    // 1. Process to track media playback reactively via playerctl follow
    Process {
        id: mprisFollower
        command: ["playerctl", "metadata", "--follow", "--format", "TITLE:{{title}}\\nARTIST:{{artist}}\\nSTATUS:{{status}}"]
        running: true
        
        onStdoutLine: (line) => {
            if (line.indexOf("TITLE:") === 0) {
                songTitle = line.substring(6).trim() || "No media playing";
            } else if (line.indexOf("ARTIST:") === 0) {
                songArtist = line.substring(7).trim() || "Unknown Artist";
            } else if (line.indexOf("STATUS:") === 0) {
                playbackStatus = line.substring(7).trim() || "Stopped";
            }
        }
    }

    // Process to control media
    Process {
        id: mediaController
        running: false
    }

    // 2. Process to query brightness level
    Process {
        id: queryBrightness
        command: ["brightnessctl", "-m"]
        running: false
        onStdoutLine: (line) => {
            // Output format: intel_backlight,backlight,450,45%,1000
            var parts = line.split(",");
            if (parts.length >= 4) {
                var pctStr = parts[3].replace("%", "");
                var pctVal = parseFloat(pctStr);
                if (!isNaN(pctVal)) {
                    brightnessLevel = pctVal / 100.0;
                }
            }
        }
    }

    // Process to apply brightness changes
    Process {
        id: setBrightnessProcess
        running: false
    }

    // Active triggers on open
    onVisibleChanged: {
        if (visible) {
            queryBrightness.start();
        }
    }

    function controlMedia(action) {
        mediaController.command = ["playerctl", action];
        mediaController.start();
    }

    function setBrightness(val) {
        var pct = Math.round(val * 100);
        setBrightnessProcess.command = ["brightnessctl", "s", pct + "%"];
        setBrightnessProcess.start();
        brightnessLevel = val;
    }

    // Physical Bounce Transition
    SpringBounce {
        id: bounceAnim
        running: DrawersService.dashboardOpen
        offset: 50
        anchors.fill: parent

        // Main Panel Card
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

            // Outer margin layout
            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 20

                // 1. PROFILE SECTION CARD
                Rectangle {
                    width: parent.width
                    height: 80
                    color: ConfigService.colors.surface
                    radius: ConfigService.getVal("widgetRadius", screen ? screen.name : "")
                    border.color: ConfigService.colors.border
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 16

                        // User Face Profile Photo
                        Rectangle {
                            width: 56
                            height: 56
                            radius: 28
                            clip: true
                            border.color: ConfigService.colors.primary
                            border.width: 1

                            Image {
                                anchors.fill: parent
                                source: utils.fileExists(utils.homePath() + "/.face") ? 
                                        "file://" + utils.homePath() + "/.face" : 
                                        "https://api.dicebear.com/7.x/bottts/svg?seed=easyrice" // fallback avatar url
                                fillMode: Image.PreserveAspectCrop
                            }
                        }

                        // Username and host info
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4

                            Text {
                                text: utils.getEnv("USER").toUpperCase()
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 14
                                font.bold: true
                                color: ConfigService.colors.onSurface
                            }

                            Text {
                                text: "EasyRice Distro rice"
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 11
                                color: ConfigService.colors.onSurfaceVariant
                            }
                        }
                    }
                }

                // 2. SLIDERS CONTROLS (Volume + Brightness)
                Column {
                    width: parent.width
                    spacing: 16

                    // Volume Slider level
                    Column {
                        width: parent.width
                        spacing: 6

                        Row {
                            width: parent.width
                            Text {
                                text: "VOLUME"
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 9
                                font.bold: true
                                color: ConfigService.colors.primary
                            }
                            Text {
                                text: Math.round(AudioService.volume * 100) + "%"
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 10
                                color: ConfigService.colors.onSurfaceVariant
                                anchors.right: parent.right
                            }
                        }

                        Slider {
                            width: parent.width
                            value: AudioService.volume
                            onMoved: {
                                AudioService.setVolume(value);
                            }
                        }
                    }

                    // Brightness Slider level
                    Column {
                        width: parent.width
                        spacing: 6

                        Row {
                            width: parent.width
                            Text {
                                text: "SCREEN BRIGHTNESS"
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 9
                                font.bold: true
                                color: ConfigService.colors.primary
                            }
                            Text {
                                text: Math.round(brightnessLevel * 100) + "%"
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 10
                                color: ConfigService.colors.onSurfaceVariant
                                anchors.right: parent.right
                            }
                        }

                        Slider {
                            width: parent.width
                            value: brightnessLevel
                            onMoved: {
                                setBrightness(value);
                            }
                        }
                    }
                }

                // 3. MPRIS MEDIA PLAYER CARD
                Rectangle {
                    width: parent.width
                    height: 140
                    color: ConfigService.colors.surface
                    radius: ConfigService.getVal("widgetRadius", screen ? screen.name : "")
                    border.color: ConfigService.colors.border
                    border.width: 1

                    Column {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12
                        anchors.verticalCenter: parent.verticalCenter

                        // Track Title & Artist
                        Column {
                            width: parent.width
                            spacing: 4

                            Text {
                                text: songTitle
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                                color: ConfigService.colors.onSurface
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                width: parent.width
                            }

                            Text {
                                text: songArtist
                                font.family: ConfigService.fontFamily
                                font.pixelSize: 11
                                color: ConfigService.colors.onSurfaceVariant
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                width: parent.width
                            }
                        }

                        // Playback Control Action Buttons
                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 24

                            // Previous Track
                            Button {
                                flat: true
                                contentItem: Text {
                                    text: "⏮"
                                    font.pixelSize: 16
                                    color: ConfigService.colors.primary
                                }
                                onClicked: controlMedia("previous")
                            }

                            // Play / Pause Toggle
                            Button {
                                flat: true
                                background: Rectangle {
                                    width: 36
                                    height: 36
                                    color: ConfigService.colors.primaryContainer
                                    radius: 18
                                    anchors.centerIn: parent
                                }
                                contentItem: Text {
                                    text: playbackStatus === "Playing" ? "⏸" : "▶"
                                    font.pixelSize: 14
                                    color: ConfigService.colors.primary
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                onClicked: controlMedia("play-pause")
                            }

                            // Next Track
                            Button {
                                flat: true
                                contentItem: Text {
                                    text: "⏭"
                                    font.pixelSize: 16
                                    color: ConfigService.colors.primary
                                }
                                onClicked: controlMedia("next")
                            }
                        }
                    }
                }
            }
        }
    }
}
