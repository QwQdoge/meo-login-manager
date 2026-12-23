/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami

QtObject {
    id: root

    // The login greeter remains self-contained (no dependency on a logged-in
    // user's QML runtime), while deriving its Material 3 tonal roles from
    // Kirigami.Theme so system dynamic colors / color schemes apply naturally.
    readonly property bool darkMode: Kirigami.Theme.backgroundColor.hslLightness < 0.5
                                     || Application.styleHints.colorScheme === Qt.Dark

    function blend(baseColor, overlayColor, amount) {
        return Qt.rgba(
            baseColor.r + (overlayColor.r - baseColor.r) * amount,
            baseColor.g + (overlayColor.g - baseColor.g) * amount,
            baseColor.b + (overlayColor.b - baseColor.b) * amount,
            1.0
        );
    }

    readonly property color accentSource: Kirigami.Theme.highlightColor.a > 0
                                          ? Kirigami.Theme.highlightColor
                                          : (darkMode ? "#CFBDFE" : "#65558F")
    readonly property color surfaceSource: Kirigami.Theme.backgroundColor.a > 0
                                           ? Kirigami.Theme.backgroundColor
                                           : (darkMode ? "#141218" : "#FDF7FF")
    readonly property color textSource: Kirigami.Theme.textColor.a > 0
                                        ? Kirigami.Theme.textColor
                                        : (darkMode ? "#E6E0E9" : "#1D1B20")

    readonly property string brandFont: "Comfortaa"
    readonly property string plainFont: "Roboto"
    readonly property string monoFont: "Roboto Mono"
    readonly property string iconFont: "Material Symbols Rounded"

    readonly property color primary: accentSource
    readonly property color onPrimary: primary.hslLightness > 0.58 ? "#1D1B20" : "#FFFFFF"
    readonly property color primaryContainer: blend(surfaceSource, primary, darkMode ? 0.32 : 0.22)
    readonly property color onPrimaryContainer: darkMode ? blend(primary, "#FFFFFF", 0.55)
                                                         : blend(primary, "#000000", 0.45)

    readonly property color secondary: blend(primary, textSource, 0.28)
    readonly property color secondaryContainer: blend(surfaceSource, secondary, darkMode ? 0.26 : 0.16)
    readonly property color onSecondaryContainer: textSource

    readonly property color tertiary: darkMode ? "#EFB8C8" : "#7E5260"
    readonly property color tertiaryContainer: darkMode ? "#633B48" : "#FFD9E3"

    readonly property color surface: surfaceSource
    readonly property color surfaceContainerLow: blend(surfaceSource, primary, darkMode ? 0.04 : 0.03)
    readonly property color surfaceContainer: blend(surfaceSource, primary, darkMode ? 0.08 : 0.06)
    readonly property color surfaceContainerHigh: blend(surfaceSource, primary, darkMode ? 0.12 : 0.10)
    readonly property color surfaceContainerHighest: blend(surfaceSource, primary, darkMode ? 0.17 : 0.14)
    readonly property color onSurface: textSource
    readonly property color onSurfaceVariant: blend(textSource, surfaceSource, 0.28)
    readonly property color outline: blend(textSource, surfaceSource, 0.52)
    readonly property color outlineVariant: blend(textSource, surfaceSource, 0.72)
    readonly property color scrim: "#000000"
    readonly property color shadow: "#000000"

    readonly property color error: Kirigami.Theme.negativeTextColor.a > 0
                                   ? Kirigami.Theme.negativeTextColor
                                   : (darkMode ? "#FFB4AB" : "#BA1A1A")
    readonly property color errorContainer: blend(surfaceSource, error, darkMode ? 0.30 : 0.18)

    readonly property color success: Kirigami.Theme.positiveTextColor.a > 0
                                     ? Kirigami.Theme.positiveTextColor
                                     : (darkMode ? "#8ED6A0" : "#256D3A")
    readonly property color successContainer: blend(surfaceSource, success, darkMode ? 0.28 : 0.18)
    readonly property color onSuccessContainer: darkMode ? blend(success, "#FFFFFF", 0.45)
                                                         : blend(success, "#000000", 0.45)

    readonly property int durationFast: 200
    readonly property int durationDefault: 250
    readonly property int durationSpatial: 500
    readonly property int durationExit: 350

    readonly property list<real> easingStandard: [0.2, 0, 0, 1]
    readonly property list<real> easingStandardAccelerate: [0.3, 0, 1, 1]
    readonly property list<real> easingStandardDecelerate: [0, 0, 0, 1]
    readonly property list<real> easingEmphasized: [
        0.05, 0, 0.133333, 0.06, 0.166666, 0.4,
        0.208333, 0.82, 0.25, 1, 1, 1
    ]
    readonly property list<real> easingEmphasizedDecelerate: [0.05, 0.7, 0.1, 1]
}
