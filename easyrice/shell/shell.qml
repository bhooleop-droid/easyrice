import Quickshell
import QtQuick
import EasyRiceHelper
import "services"
import "bar"
import "launcher"
import "notifications"
import "dashboard"

ShellRoot {
    id: rootRoot

    // Utility C++ helper
    EasyRiceUtils {
        id: utils
    }

    // Process to run the IPC UNIX socket server in background
    Process {
        id: ipcServer
        command: [
            "python3", "-u", "-c",
            "import socket, os, sys\n" +
            "path = os.path.expanduser('~/.config/easyrice/ipc.sock')\n" +
            "try:\n" +
            "    if os.path.exists(path): os.remove(path)\n" +
            "    os.makedirs(os.path.dirname(path), exist_ok=True)\n" +
            "    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)\n" +
            "    s.bind(path)\n" +
            "    s.listen(5)\n" +
            "    while True:\n" +
            "        conn, addr = s.accept()\n" +
            "        try:\n" +
            "            data = conn.recv(1024)\n" +
            "            if data:\n" +
            "                cmd = data.decode('utf-8').strip()\n" +
            "                print(cmd, flush=True)\n" +
            "        except:\n" +
            "            pass\n" +
            "        finally:\n" +
            "            conn.close()\n" +
            "except Exception as e:\n" +
            "    print('IPC Error:', e, file=sys.stderr)\n" +
            "    sys.exit(1)"
        ]
        running: true
        onStdoutLine: (line) => {
            handleIpcCommand(line);
        }
    }

    // Process to regenerate dynamic colors when wallpaper is set
    Process {
        id: themeGenerator
        running: false
        onExited: {
            // Reload tokens configuration dynamically
            ConfigService.loadConfig();
        }
    }

    function handleIpcCommand(cmd) {
        var clean = cmd.trim();
        if (clean === "toggle launcher") {
            DrawersService.toggleLauncher();
        } else if (clean === "toggle dashboard") {
            DrawersService.toggleDashboard();
        } else if (clean === "toggle notifications") {
            DrawersService.toggleNotifications();
        } else if (clean === "close all") {
            DrawersService.closeAll();
        } else if (clean.indexOf("wallpaper set ") === 0) {
            var path = clean.substring(14).trim();
            if (path) {
                var home = utils.homePath();
                var dynamicScript = home + "/.config/quickshell/easyrice/themes/dynamic.py";
                themeGenerator.command = ["python3", dynamicScript, path];
                themeGenerator.start();
            }
        }
    }

    // Instantiate layout components for all active screens
    Variants {
        model: Quickshell.screens
        delegate: Component {
            id: monitorDelegate
            
            // Instantiates QML windows per monitor
            QtObject {
                // Status bar docked to the top
                property var barWindow: Bar {
                    screen: modelData
                }

                // Application & Wallpaper Launcher overlay
                property var launcherWindow: Launcher {
                    screen: modelData
                }

                // Notification popup system
                property var notificationWindow: Notifications {
                    screen: modelData
                }

                // Media & System Dashboard tray
                property var dashboardWindow: Dashboard {
                    screen: modelData
                }
            }
        }
    }
}
