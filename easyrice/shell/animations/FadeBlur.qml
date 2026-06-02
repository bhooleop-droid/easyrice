import QtQuick
import QtQuick.Effects
import "../services"

Item {
    id: root

    property bool running: false
    property real maxBlurRadius: ConfigService.animBlurStrength
    property int duration: Easing.durationMed
    property int curve: Easing.curvePanel

    default property alias content: sourceContainer.data

    // The raw content container (kept hidden so it's only rendered through MultiEffect)
    Item {
        id: sourceContainer
        anchors.fill: parent
        visible: false
    }

    MultiEffect {
        id: effect
        anchors.fill: parent
        source: sourceContainer
        
        layer.enabled: true
        layer.smooth: true

        // Control properties
        opacity: root.running ? 1.0 : 0.0
        
        blurEnabled: true
        blurMaxRadius: root.maxBlurRadius
        // blur ranges from 0.0 (unblurred) to 1.0 (fully blurred)
        blur: root.running ? 0.0 : 1.0

        Behavior on opacity {
            NumberAnimation {
                duration: root.duration
                easing.type: root.curve
            }
        }

        Behavior on blur {
            NumberAnimation {
                duration: root.duration
                easing.type: root.curve
            }
        }
    }
}
