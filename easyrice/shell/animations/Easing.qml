pragma Singleton
import QtQuick
import "../services"

QtObject {
    id: root

    readonly property int durationShort: ConfigService.animDurationShort
    readonly property int durationMed: ConfigService.animDurationMed
    readonly property int durationLong: ConfigService.animDurationLong

    // Maps string config names to Qt Easing enums
    function getCurveEnum(name) {
        switch (name) {
            case "OutCubic": return Easing.OutCubic;
            case "OutQuint": return Easing.OutQuint;
            case "OutExpo": return Easing.OutExpo;
            case "OutBack": return Easing.OutBack;
            case "InOutQuad": return Easing.InOutQuad;
            case "Linear": return Easing.Linear;
            default: return Easing.OutQuint;
        }
    }

    readonly property int curveMicro: getCurveEnum(ConfigService.animEasingMicro)
    readonly property int curvePanel: getCurveEnum(ConfigService.animEasingPanel)
    readonly property int curveFull: getCurveEnum(ConfigService.animEasingFull)
}
