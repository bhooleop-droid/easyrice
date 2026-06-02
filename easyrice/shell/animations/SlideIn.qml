import QtQuick

Item {
    id: root

    property bool running: false
    property string direction: "Bottom" // "Top", "Bottom", "Left", "Right"
    property int offset: 50
    property int duration: Easing.durationMed
    property int curve: Easing.curvePanel

    // Expose default property to wrap child QML elements directly
    default property alias content: container.data

    Item {
        id: container
        anchors.fill: parent
        
        // GPU Compositing Layer enabled for high-performance translations
        layer.enabled: true
        layer.smooth: true

        transform: Translate {
            id: trans
            
            // Calculate target position based on running state and direction
            x: root.direction === "Left" ? (root.running ? 0 : -root.offset) :
               root.direction === "Right" ? (root.running ? 0 : root.offset) : 0
               
            y: root.direction === "Top" ? (root.running ? 0 : -root.offset) :
               root.direction === "Bottom" ? (root.running ? 0 : root.offset) : 0

            // Smooth reactive behaviors driven by Design Tokens (Easing.qml)
            Behavior on x {
                NumberAnimation {
                    duration: root.duration
                    easing.type: root.curve
                }
            }

            Behavior on y {
                NumberAnimation {
                    duration: root.duration
                    easing.type: root.curve
                }
            }
        }
    }
}
