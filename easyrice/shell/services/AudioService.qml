pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: root

    property real volume: 0.5
    property bool muted: false

    // Query helper process
    Process {
        id: queryProcess
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: false
        
        onStdoutLine: (line) => {
            parseVolume(line);
        }
    }

    // Event listener process
    Process {
        id: eventListener
        command: ["pactl", "subscribe"]
        running: true
        
        onStdoutLine: (line) => {
            if (line.indexOf("sink") !== -1 || line.indexOf("change") !== -1) {
                queryProcess.start();
            }
        }
        
        Component.onCompleted: {
            queryProcess.start();
        }
    }

    // Periodic fallback timer (in case pactl subscribe is unavailable or slow)
    Timer {
        interval: 1500
        running: true
        repeat: true
        onTriggered: {
            if (!queryProcess.running) {
                queryProcess.start();
            }
        }
    }

    // Helper process to run change commands
    Process {
        id: controlProcess
        running: false
    }

    function parseVolume(line) {
        // Sample outputs:
        // "Volume: 0.50"
        // "Volume: 0.50 [MUTED]"
        var clean = line.replace(/\s+/g, " ").trim();
        var parts = clean.split(" ");
        if (parts.length >= 2) {
            var volVal = parseFloat(parts[1]);
            if (!isNaN(volVal)) {
                volume = volVal;
            }
            muted = (parts.length >= 3 && parts[2] === "[MUTED]");
        }
    }

    // Public Audio Controls
    function setVolume(val) {
        // Clamp to 0.0 - 1.5 (allow boosting up to 150%)
        var target = Math.max(0.0, Math.min(1.5, val));
        controlProcess.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", target.toFixed(2)];
        controlProcess.start();
        volume = target;
    }

    function changeVolume(delta) {
        var target = volume + delta;
        setVolume(target);
    }

    function toggleMute() {
        controlProcess.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"];
        controlProcess.start();
        muted = !muted;
    }
}
