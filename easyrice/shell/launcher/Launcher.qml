import Quickshell
import QtQuick
import QtQuick.Controls
import EasyRiceHelper
import "../services"
import "../animations"

FloatingWindow {
    id: launcherWindow

    screen: null
    
    // Position: Center of the screen
    width: 520
    height: 580
    x: screen.x + (screen.width - width) / 2
    y: screen.y + (screen.height - height) / 2

    // Control visibility and state
    visible: DrawersService.launcherOpen || scaleAnim.running
    color: "transparent"

    EasyRiceUtils {
        id: utils
    }

    // Properties for applications and wallpapers list
    property var allApps: []
    property var filteredApps: []
    property var wallpapers: []
    property string wallpapersDir: utils.homePath() + "/Pictures/Wallpapers"

    Component.onCompleted: {
        allApps = utils.getApplications();
        filterApps("");
        loadWallpapers();
    }

    // React to drawer open state
    onVisibleChanged: {
        if (visible) {
            searchField.text = "";
            filterApps("");
            searchField.forceActiveFocus();
        }
    }

    function filterApps(query) {
        if (!query) {
            filteredApps = allApps.slice(0, 6);
            return;
        }
        var res = [];
        var q = query.toLowerCase().trim();
        for (var i = 0; i < allApps.length; i++) {
            var app = allApps[i];
            if (app.name.toLowerCase().indexOf(q) !== -1) {
                res.push(app);
                if (res.length >= 6) break;
            }
        }
        filteredApps = res;
    }

    function loadWallpapers() {
        var list = utils.getWallpapers(wallpapersDir);
        var fullPaths = [];
        for (var i = 0; i < list.length; i++) {
            fullPaths.push(wallpapersDir + "/" + list[i]);
        }
        wallpapers = fullPaths;
    }

    function applyWallpaper(path) {
        var home = utils.homePath();
        var dynamicScript = home + "/.config/quickshell/easyrice/themes/dynamic.py";
        
        // 1. Run Material You generation
        utils.launchProcess("python3 " + dynamicScript + " \"" + path + "\"");
        
        // 2. Set active wallpaper via swww / hyprpaper / feh
        utils.launchProcess("swww img \"" + path + "\" --transition-type outer --transition-pos 0.5,0.5 || hyprpaper -f \"" + path + "\" || feh --bg-fill \"" + path + "\"");
        
        // 3. Reload config service
        ConfigService.loadConfig();
    }

    // Zoom scale pop-in animation
    ScaleIn {
        id: scaleAnim
        running: DrawersService.launcherOpen
        anchors.fill: parent

        // Launcher panel card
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
                spacing: 16

                // Search Bar Input
                Rectangle {
                    width: parent.width
                    height: 48
                    color: ConfigService.colors.surface
                    radius: ConfigService.getVal("widgetRadius", screen ? screen.name : "")
                    border.color: searchField.activeFocus ? ConfigService.colors.primary : ConfigService.colors.border
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        Text {
                            text: "🔍"
                            font.pixelSize: 14
                            anchors.verticalCenter: parent.verticalCenter
                            color: ConfigService.colors.onSurfaceVariant
                        }

                        TextInput {
                            id: searchField
                            width: parent.width - 40
                            anchors.verticalCenter: parent.verticalCenter
                            color: ConfigService.colors.onSurface
                            font.family: ConfigService.fontFamily
                            font.pixelSize: 13
                            focus: true
                            selectByMouse: true
                            
                            onTextChanged: {
                                filterApps(text);
                            }

                            onAccepted: {
                                if (filteredApps.length > 0) {
                                    utils.launchProcess(filteredApps[0].exec);
                                    DrawersService.closeAll();
                                }
                            }
                        }
                    }
                }

                // Apps Section Title
                Text {
                    text: "APPLICATIONS"
                    font.family: ConfigService.fontFamily
                    font.pixelSize: 9
                    font.bold: true
                    color: ConfigService.colors.primary
                }

                // Applications List View
                Column {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: filteredApps
                        delegate: Rectangle {
                            width: parent.width
                            height: 40
                            color: appMouse.hovered ? ConfigService.colors.surfaceVariant : "transparent"
                            radius: ConfigService.getVal("widgetRadius", screen ? screen.name : "")

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                spacing: 12
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    text: "🚀"
                                    font.pixelSize: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: modelData.name
                                    color: ConfigService.colors.onSurface
                                    font.family: ConfigService.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            HoverHandler {
                                id: appMouse
                            }

                            TapHandler {
                                onTapped: {
                                    utils.launchProcess(modelData.exec);
                                    DrawersService.closeAll();
                                }
                            }
                        }
                    }
                }

                // Wallpapers Section Title
                Text {
                    text: "DYNAMIC WALLPAPERS"
                    font.family: ConfigService.fontFamily
                    font.pixelSize: 9
                    font.bold: true
                    color: ConfigService.colors.primary
                }

                // Wallpapers Horizontal Flow / Grid
                Grid {
                    columns: 4
                    spacing: 12
                    width: parent.width

                    Repeater {
                        model: wallpapers.slice(0, 4) // Show first 4 wallpapers for quick switch
                        delegate: Rectangle {
                            width: 108
                            height: 72
                            radius: 8
                            clip: true
                            border.color: wallMouse.hovered ? ConfigService.colors.primary : ConfigService.colors.border
                            border.width: 2

                            Image {
                                anchors.fill: parent
                                source: "file://" + modelData
                                fillMode: Image.PreserveAspectCrop
                            }

                            HoverHandler {
                                id: wallMouse
                            }

                            TapHandler {
                                onTapped: {
                                    applyWallpaper(modelData);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
