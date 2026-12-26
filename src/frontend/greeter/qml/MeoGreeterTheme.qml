/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls
import org.kde.plasma.login as PlasmaLogin

QtObject {
    id: root

    // Derive Material 3 tonal roles directly from ~plasmalogin/.config/kdeglobals
    // via PlasmaLogin.DynamicTheme (independent of QT_QPA_PLATFORMTHEME), falling
    // back to SystemPalette or a refined dark M3 surface if unsynced.
    property SystemPalette sysPalette: SystemPalette {
        colorGroup: SystemPalette.Active
    }

    readonly property bool hasKdeGlobals: PlasmaLogin.DynamicTheme.available

    readonly property bool isUnsyncedDefaultBreeze:
        !hasKdeGlobals
        && (Qt.colorEqual(sysPalette.highlight, "#3daee9")
            || Qt.colorEqual(sysPalette.highlight, "#308cc6")
            || Qt.colorEqual(sysPalette.highlight, "#0078d7"))

    readonly property bool darkMode: hasKdeGlobals
                                     ? PlasmaLogin.DynamicTheme.surface.hslLightness < 0.5
                                     : (isUnsyncedDefaultBreeze
                                        ? true
                                        : (sysPalette.window.hslLightness < 0.5
                                           || Application.styleHints.colorScheme === Qt.Dark))

    function blend(baseColor, overlayColor, amount) {
        return Qt.rgba(
            baseColor.r + (overlayColor.r - baseColor.r) * amount,
            baseColor.g + (overlayColor.g - baseColor.g) * amount,
            baseColor.b + (overlayColor.b - baseColor.b) * amount,
            1.0
        );
    }

    readonly property color accentSource: hasKdeGlobals
                                          ? PlasmaLogin.DynamicTheme.primary
                                          : ((!isUnsyncedDefaultBreeze && sysPalette.highlight.a > 0)
                                             ? sysPalette.highlight
                                             : (darkMode ? "#CFBDFE" : "#65558F"))
    readonly property color surfaceSource: hasKdeGlobals
                                           ? PlasmaLogin.DynamicTheme.surface
                                           : ((!isUnsyncedDefaultBreeze && sysPalette.window.a > 0)
                                              ? sysPalette.window
                                              : (darkMode ? "#1A1820" : "#FAF6FF"))
    readonly property color textSource: hasKdeGlobals
                                        ? PlasmaLogin.DynamicTheme.onSurface
                                        : ((!isUnsyncedDefaultBreeze && sysPalette.windowText.a > 0)
                                           ? sysPalette.windowText
                                           : (darkMode ? "#EDE7F3" : "#1D1B20"))

    readonly property string brandFont: "Comfortaa"
    readonly property string plainFont: "Roboto"
    readonly property string monoFont: "Roboto Mono"
    readonly property string iconFont: "Material Symbols Rounded"

    readonly property color primary: accentSource
    readonly property color onPrimary: primary.hslLightness > 0.56 ? "#1B1722" : "#FFFFFF"
    readonly property color primaryContainer: blend(surfaceSource, primary, darkMode ? 0.34 : 0.22)
    readonly property color onPrimaryContainer: darkMode
                                                ? blend(primary, "#FFFFFF", 0.58)
                                                : blend(primary, "#000000", 0.48)

    readonly property color secondary: blend(primary, textSource, 0.28)
    readonly property color secondaryContainer: blend(surfaceSource, secondary, darkMode ? 0.26 : 0.16)
    readonly property color onSecondaryContainer: textSource

    readonly property color tertiary: darkMode ? "#EFB8C8" : "#7E5260"
    readonly property color tertiaryContainer: darkMode ? "#633B48" : "#FFD9E3"

    readonly property color surface: surfaceSource
    readonly property color surfaceContainerLow: blend(surfaceSource, primary, darkMode ? 0.05 : 0.03)
    readonly property color surfaceContainer: blend(surfaceSource, primary, darkMode ? 0.10 : 0.06)
    readonly property color surfaceContainerHigh: blend(surfaceSource, primary, darkMode ? 0.15 : 0.10)
    readonly property color surfaceContainerHighest: blend(surfaceSource, primary, darkMode ? 0.21 : 0.15)
    readonly property color onSurface: textSource
    readonly property color onSurfaceVariant: blend(textSource, surfaceSource, 0.26)
    readonly property color outline: blend(textSource, surfaceSource, 0.48)
    readonly property color outlineVariant: blend(textSource, surfaceSource, 0.68)
    readonly property color scrim: "#000000"
    readonly property color shadow: "#000000"

    readonly property color error: darkMode ? "#FFB4AB" : "#BA1A1A"
    readonly property color errorContainer: darkMode ? "#93000A" : "#FFDAD6"
    readonly property color onErrorContainer: darkMode ? "#FFDAD6" : "#410002"

    readonly property color success: darkMode ? "#8ED6A0" : "#256D3A"
    readonly property color successContainer: darkMode ? "#164A27" : "#D8F3DC"
    readonly property color onSuccessContainer: darkMode ? "#C1F1CB" : "#123C20"

    readonly property int durationFast: 150
    readonly property int durationDefault: 200
    readonly property int durationSpatial: 340
    readonly property int durationExit: 240

    readonly property list<real> easingStandard: [0.2, 0, 0, 1]
    readonly property list<real> easingStandardAccelerate: [0.3, 0, 1, 1]
    readonly property list<real> easingStandardDecelerate: [0, 0, 0, 1]
    readonly property list<real> easingEmphasized: [
        0.05, 0, 0.133333, 0.06, 0.166666, 0.4,
        0.208333, 0.82, 0.25, 1, 1, 1
    ]
    readonly property list<real> easingEmphasizedDecelerate: [0.05, 0.7, 0.1, 1]
}
