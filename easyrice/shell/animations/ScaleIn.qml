import QtQuick
import "../services"

Item {
    id: root

    property bool running: false
    property real startScale: ConfigService.animScaleFrom
    property int duration: Easing.durationShort
    property int curve: Easing.getCurveEnum("OutBack") // Default bouncy for widgets

    default property alias content: container.data

    Item {
        id: container
        anchors.fill: parent
        
        layer.enabled: true
        layer.smooth: true

        opacity: root.running ? 1.0 : 0.0
        scale: root.running ? 1.0 : root.startScale

        Behavior on opacity {
            NumberAnimation {
                duration: root.duration
                easing.type: root.curve
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: root.duration
                easing.type: root.curve
            }
        }
    }
}
