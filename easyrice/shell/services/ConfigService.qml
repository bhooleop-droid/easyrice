pragma Singleton
import QtQuick
import EasyRiceHelper

QtObject {
    id: root

    // Instantiate C++ helper
    EasyRiceUtils {
        id: utils
    }

    // Default configuration values
    property int animDurationShort: 150
    property int animDurationMed: 300
    property int animDurationLong: 500
    property string animEasingMicro: "OutCubic"
    property string animEasingPanel: "OutQuint"
    property string animEasingFull: "OutExpo"
    property real animBlurStrength: 16.0
    property real animScaleFrom: 0.85

    property int barHeight: 44
    property int barPadding: 8
    property int barSpacing: 12
    property int cornerRadius: 12
    property int widgetRadius: 8
    property int panelRadius: 16
    property int launcherWidth: 520
    property int notifWidth: 360

    property string fontFamily: "Outfit, sans-serif"
    property int fontSize: 11
    property string fontWeightNormal: "Normal"
    property string fontWeightBold: "Bold"

    // Colors properties
    property var colors: {
        "primary": "#b9c8da",
        "onPrimary": "#243240",
        "primaryContainer": "#3a4957",
        "onPrimaryContainer": "#d5e4f7",
        "secondary": "#cbd5e1",
        "onSecondary": "#334155",
        "background": "#0f172a",
        "onBackground": "#cbd5e1",
        "surface": "#1e293b",
        "onSurface": "#f1f5f9",
        "surfaceVariant": "#334155",
        "onSurfaceVariant": "#cbd5e1",
        "outline": "#475569",
        "error": "#fda4af",
        "onError": "#4c0519",
        "success": "#86efac",
        "onSuccess": "#052e16",
        "border": "#334155"
    }

    // Raw dictionaries for dynamic overrides
    property var globalTokens: ({})
    property var monitorTokens: ({}) // Format: { "eDP-1": { "barHeight": 38 } }

    Component.onCompleted: {
        loadConfig();
    }

    function loadConfig() {
        var home = utils.homePath();
        var configDir = home + "/.config/easyrice";
        var tokensPath = configDir + "/tokens.json";
        var themePath = configDir + "/schemes/dynamic.json";

        // 1. Read Global Tokens
        if (utils.fileExists(tokensPath)) {
            try {
                var tokensContent = utils.readTextFile(tokensPath);
                var tokens = JSON.parse(tokensContent);
                globalTokens = tokens;
                
                // Map properties
                if (tokens.animDurationShort !== undefined) animDurationShort = tokens.animDurationShort;
                if (tokens.animDurationMed !== undefined) animDurationMed = tokens.animDurationMed;
                if (tokens.animDurationLong !== undefined) animDurationLong = tokens.animDurationLong;
                if (tokens.animEasingMicro !== undefined) animEasingMicro = tokens.animEasingMicro;
                if (tokens.animEasingPanel !== undefined) animEasingPanel = tokens.animEasingPanel;
                if (tokens.animEasingFull !== undefined) animEasingFull = tokens.animEasingFull;
                if (tokens.animBlurStrength !== undefined) animBlurStrength = tokens.animBlurStrength;
                if (tokens.animScaleFrom !== undefined) animScaleFrom = tokens.animScaleFrom;

                if (tokens.barHeight !== undefined) barHeight = tokens.barHeight;
                if (tokens.barPadding !== undefined) barPadding = tokens.barPadding;
                if (tokens.barSpacing !== undefined) barSpacing = tokens.barSpacing;
                if (tokens.cornerRadius !== undefined) cornerRadius = tokens.cornerRadius;
                if (tokens.widgetRadius !== undefined) widgetRadius = tokens.widgetRadius;
                if (tokens.panelRadius !== undefined) panelRadius = tokens.panelRadius;
                if (tokens.launcherWidth !== undefined) launcherWidth = tokens.launcherWidth;
                if (tokens.notifWidth !== undefined) notifWidth = tokens.notifWidth;

                if (tokens.fontFamily !== undefined) fontFamily = tokens.fontFamily;
                if (tokens.fontSize !== undefined) fontSize = tokens.fontSize;
                if (tokens.fontWeightNormal !== undefined) fontWeightNormal = tokens.fontWeightNormal;
                if (tokens.fontWeightBold !== undefined) fontWeightBold = tokens.fontWeightBold;

                if (tokens.colors !== undefined) {
                    // Update default fallback colors
                    for (var key in tokens.colors) {
                        colors[key] = tokens.colors[key];
                    }
                }
            } catch (e) {
                console.warn("[EasyRice] Failed to parse tokens.json: " + e);
            }
        }

        // 2. Read Dynamic Theme Colors (updates palette)
        if (utils.fileExists(themePath)) {
            try {
                var themeContent = utils.readTextFile(themePath);
                var themeColors = JSON.parse(themeContent);
                var updatedColors = {};
                
                // Copy current colors
                for (var k in colors) {
                    updatedColors[k] = colors[k];
                }
                
                // Override with dynamic values
                for (var tk in themeColors) {
                    updatedColors[tk] = themeColors[tk];
                }
                
                colors = updatedColors;
            } catch (e) {
                console.warn("[EasyRice] Failed to parse dynamic.json theme: " + e);
            }
        }
    }

    // Function to retrieve tokens dynamically with monitor overrides
    function getVal(key, monitorName) {
        if (!monitorName) return root[key];

        // Lazy load monitor override tokens if not loaded yet
        if (monitorTokens[monitorName] === undefined) {
            var home = utils.homePath();
            var monitorTokensPath = home + "/.config/easyrice/monitors/" + monitorName + "/tokens.json";
            if (utils.fileExists(monitorTokensPath)) {
                try {
                    var content = utils.readTextFile(monitorTokensPath);
                    var overrides = JSON.parse(content);
                    monitorTokens[monitorName] = overrides;
                } catch (e) {
                    console.warn("[EasyRice] Failed to parse monitor override for " + monitorName + ": " + e);
                    monitorTokens[monitorName] = {};
                }
            } else {
                monitorTokens[monitorName] = {};
            }
        }

        var monitorOverrides = monitorTokens[monitorName];
        if (monitorOverrides && monitorOverrides[key] !== undefined) {
            return monitorOverrides[key];
        }

        // Fallback to global values
        if (globalTokens && globalTokens[key] !== undefined) {
            return globalTokens[key];
        }

        return root[key];
    }
}
