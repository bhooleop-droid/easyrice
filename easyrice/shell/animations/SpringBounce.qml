import QtQuick

Item {
    id: root

    property bool running: false
    property real damping: 0.65 // Elasticity dampener
    property real mass: 1.0
    property real epsilon: 0.05
    property real springStrength: 4.8
    property int offset: 40 // Starting offset for bounce slide

    default property alias content: container.data

    Item {
        id: container
        anchors.fill: parent
        
        layer.enabled: true
        layer.smooth: true

        opacity: root.running ? 1.0 : 0.0

        transform: Translate {
            y: root.running ? 0 : root.offset

            Behavior on y {
                SpringAnimation {
                    spring: root.springStrength
                    damping: root.damping
                    mass: root.mass
                    epsilon: root.epsilon
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutQuad
            }
        }
    }
}
