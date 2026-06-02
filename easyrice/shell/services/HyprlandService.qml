pragma Singleton
import QtQuick
import Quickshell
import EasyRiceHelper

QtObject {
    id: root

    property int activeWorkspace: 1
    property string activeWindowTitle: ""
    property string activeWindowClass: ""
    property var activeWorkspaces: [1] // list of workspace IDs with open windows

    EasyRiceUtils {
        id: utils
    }

    // Process to run inline Python listening to Hyprland event socket
    Process {
        id: socketListener
        command: [
            "python3", "-u", "-c",
            "import socket, os, sys\n" +
            "sig = os.environ.get('HYPRLAND_INSTANCE_SIGNATURE')\n" +
            "if not sig:\n" +
            "    sys.exit(1)\n" +
            "rdir = os.environ.get('XDG_RUNTIME_DIR', '/run/user/1000')\n" +
            "path = f'{rdir}/hypr/{sig}/.socket2.sock'\n" +
            "try:\n" +
            "    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)\n" +
            "    s.connect(path)\n" +
            "    while True:\n" +
            "        data = s.recv(1024)\n" +
            "        if not data: break\n" +
            "        lines = data.decode('utf-8').split('\\n')\n" +
            "        for line in lines:\n" +
            "            if line:\n" +
            "                sys.stdout.write(line + '\\n')\n" +
            "                sys.stdout.flush()\n" +
            "except Exception as e:\n" +
            "    print('ERROR:', e, file=sys.stderr)\n" +
            "    sys.exit(1)"
        ]
        running: true
        
        onStdoutLine: (line) => {
            handleHyprlandEvent(line);
        }
    }

    // Process to query active state on startup
    Process {
        id: startupQuery
        command: ["hyprctl", "activeworkspace", "-j"]
        running: false
        onStdoutLine: (line) => {
            try {
                var info = JSON.parse(line);
                if (info && info.id) {
                    activeWorkspace = info.id;
                }
            } catch(e) {}
        }
    }

    // Process to query active workspaces list
    Process {
        id: workspacesQuery
        command: ["hyprctl", "workspaces", "-j"]
        running: false
        onStdoutLine: (line) => {
            try {
                var list = JSON.parse(line);
                var activeIds = [];
                for (var i = 0; i < list.length; i++) {
                    activeIds.push(list[i].id);
                }
                activeWorkspaces = activeIds;
            } catch(e) {}
        }
    }

    // Helper command executor
    Process {
        id: dispatchProcess
        running: false
    }

    Component.onCompleted: {
        startupQuery.start();
        workspacesQuery.start();
    }

    function handleHyprlandEvent(line) {
        var parts = line.split(">>");
        if (parts.length < 2) return;
        
        var eventName = parts[0];
        var eventData = parts[1];

        if (eventName === "workspace") {
            var wsId = parseInt(eventData);
            if (!isNaN(wsId)) {
                activeWorkspace = wsId;
            }
            workspacesQuery.start();
        } else if (eventName === "focusedmon") {
            // Data: DP-1,3
            var subparts = eventData.split(",");
            if (subparts.length >= 2) {
                var monWsId = parseInt(subparts[1]);
                if (!isNaN(monWsId)) {
                    activeWorkspace = monWsId;
                }
            }
            workspacesQuery.start();
        } else if (eventName === "activewindow") {
            // Data: class,title
            var commaIdx = eventData.indexOf(",");
            if (commaIdx !== -1) {
                activeWindowClass = eventData.substring(0, commaIdx);
                activeWindowTitle = eventData.substring(commaIdx + 1);
            } else {
                activeWindowClass = "";
                activeWindowTitle = "";
            }
        } else if (eventName === "createwindow" || eventName === "destroywindow" || eventName === "movewindow") {
            workspacesQuery.start();
        }
    }

    // Public Hyprland Actions
    function changeWorkspace(id) {
        dispatchProcess.command = ["hyprctl", "dispatch", "workspace", String(id)];
        dispatchProcess.start();
    }

    function closeWindow() {
        dispatchProcess.command = ["hyprctl", "dispatch", "killactive"];
        dispatchProcess.start();
    }
}
