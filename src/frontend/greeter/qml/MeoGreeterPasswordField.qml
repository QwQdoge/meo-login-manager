/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Self-contained Caelestia-faithful Material 3 expressive pill password field
 * matching MeoLockScreenPasswordField.qml:
 * - Fast 200ms pill width expansion
 * - Each typed char pops in as a shuffled M3 shape, holds 180ms, then smoothly
 *   morphs into a small circle (scale 2/3)
 * - Submit button smoothly morphs from Circle (arrow icon) to Arrow (90 deg)
 */

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.TextField {
    id: field

    property bool showPassword: false
    property bool failed: false
    readonly property bool hasInput: text.length > 0
    readonly property var shapeQueue: {
        const shapes = [
            "Slanted", "Arch", "Fan", "Arrow", "SemiCircle", "Triangle",
            "Diamond", "ClamShell", "Pentagon", "Gem", "Sunny",
            "VerySunny", "Cookie4Sided", "Ghostish", "SoftBurst"
        ];
        for (let i = shapes.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            const tmp = shapes[i];
            shapes[i] = shapes[j];
            shapes[j] = tmp;
        }
        return shapes;
    }
    readonly property real charBaseSize: 16
    readonly property real emptyFieldWidth: 304
    readonly property real filledFieldWidth: Math.min(480,
                                                      Math.max(360,
                                                               parent ? parent.width * 0.8 : 480))
    property real submitMorphProgress: hasInput ? 1.0 : 0.0
    property alias submitButton: submitBtn

    signal unlockRequested()

    implicitWidth: hasInput ? filledFieldWidth : emptyFieldWidth
    implicitHeight: 64
    leftPadding: 64
    rightPadding: 64
    verticalAlignment: TextInput.AlignVCenter
    selectByMouse: true
    cursorVisible: visible && (showPassword || !hasInput)
    echoMode: showPassword ? TextInput.Normal : TextInput.Password
    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                      | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText

    font.family: meoTheme.plainFont
    font.pixelSize: 16
    color: showPassword ? meoTheme.onSurface : "transparent"
    placeholderTextColor: meoTheme.onSurfaceVariant
    selectionColor: Qt.alpha(meoTheme.primary, 0.28)
    selectedTextColor: showPassword ? meoTheme.onSurface : "transparent"

    Accessible.name: placeholderText
    Accessible.description: i18nd("plasma_login", "Enter your password to sign in")

    MeoGreeterTheme {
        id: meoTheme
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
        }
    }

    Behavior on submitMorphProgress {
        NumberAnimation {
            duration: 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: meoTheme.easingEmphasized
        }
    }

    onAccepted: {
        if (hasInput) {
            unlockRequested();
        }
    }

    // Polar radial sample of an expressive M3 shape at angle theta in [0, 2*pi),
    // smoothly blended with unit circle (1.0) via morphProgress in [0, 1].
    function shapeRadiusAt(kind, theta) {
        function polyR(sides, phase) {
            const step = (Math.PI * 2) / sides;
            const a = ((theta - phase) % step + step) % step - step / 2;
            return Math.min(1.0, Math.cos(Math.PI / sides) / Math.max(0.25, Math.cos(a)));
        }
        function starR(points, innerRatio, phase) {
            const wave = 0.5 + 0.5 * Math.cos(points * (theta - phase));
            return innerRatio + (1.0 - innerRatio) * wave;
        }
        switch (kind) {
        case "Triangle": return polyR(3, -Math.PI / 2);
        case "Diamond": return polyR(4, -Math.PI / 2);
        case "Pentagon": return polyR(5, -Math.PI / 2);
        case "ClamShell":
        case "Gem": return polyR(6, 0);
        case "Slanted": return 0.78 + 0.22 * Math.cos(2 * (theta - Math.PI / 5));
        case "Cookie4Sided": return starR(4, 0.68, Math.PI / 4);
        case "Sunny": return starR(8, 0.72, -Math.PI / 2);
        case "VerySunny": return starR(10, 0.66, -Math.PI / 2);
        case "SoftBurst": return starR(6, 0.70, 0);
        case "Arch":
        case "SemiCircle": return Math.sin(theta) > 0.25 ? 0.72 : 1.0;
        case "Fan": return 0.74 + 0.26 * Math.cos(3 * (theta - Math.PI / 6));
        case "Ghostish": return 0.76 + 0.24 * Math.sin(3 * theta);
        case "Arrow": {
            // Expressive rounded arrowhead pointing up (-pi/2)
            const a = theta + Math.PI / 2;
            const c = Math.cos(a);
            if (c > 0) return 0.66 + 0.34 * Math.pow(c, 1.4);
            return 0.52 + 0.42 * Math.abs(Math.sin(a));
        }
        default: return 1.0;
        }
    }

    background: Rectangle {
        radius: height / 2
        color: Qt.alpha(meoTheme.surfaceContainer, 0.92)
        border.width: field.failed || field.activeFocus ? 2 : 1
        border.color: field.failed
                      ? meoTheme.error
                      : (field.activeFocus ? meoTheme.primary : Qt.alpha(meoTheme.outlineVariant, 0.65))

        Behavior on border.color {
            ColorAnimation {
                duration: 150
                easing.type: Easing.BezierSpline
                easing.bezierCurve: meoTheme.easingStandard
            }
        }
    }

    // Leading lock icon when empty
    Kirigami.Icon {
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 22
        source: "object-locked"
        isMask: true
        color: meoTheme.onSurfaceVariant
        visible: !field.hasInput
    }

    // Leading visibility toggle when typing
    QQC2.AbstractButton {
        id: visibilityBtn
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        height: 44
        visible: field.hasInput
        focusPolicy: Qt.NoFocus
        hoverEnabled: true
        Accessible.name: field.showPassword
                         ? i18nd("plasma_login", "Hide password")
                         : i18nd("plasma_login", "Show password")
        onClicked: field.showPassword = !field.showPassword

        background: Rectangle {
            radius: width / 2
            color: visibilityBtn.pressed
                   ? Qt.alpha(meoTheme.onSurface, 0.16)
                   : (visibilityBtn.hovered ? Qt.alpha(meoTheme.onSurface, 0.08) : "transparent")
        }

        contentItem: Item {
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 22
                height: 22
                source: field.showPassword ? "view-hidden" : "view-visible"
                isMask: true
                color: meoTheme.onSurfaceVariant
            }
        }
    }

    // Caelestia-style expressive character mask:
    // Each typed char pops in as a shuffled M3 shape, holds 180ms, then morphs smoothly into a small circle.
    Item {
        id: expressivePasswordMask
        anchors.left: parent.left
        anchors.leftMargin: field.leftPadding
        anchors.right: parent.right
        anchors.rightMargin: field.rightPadding
        anchors.verticalCenter: parent.verticalCenter
        height: Math.max(32, field.charBaseSize * 1.8)
        visible: field.hasInput && !field.showPassword
        clip: true

        ListView {
            id: maskList
            anchors.centerIn: parent
            width: Math.min(parent.width, contentWidth)
            height: parent.height
            orientation: ListView.Horizontal
            spacing: 4
            interactive: false
            model: field.showPassword ? 0 : field.text.length
            contentX: Math.max(0, contentWidth - width)

            delegate: Item {
                id: charItem
                required property int index

                implicitWidth: field.charBaseSize
                implicitHeight: maskList.height
                width: implicitWidth
                height: implicitHeight
                property real morphToCircle: 0.0
                property real shapeScale: 1.0

                ListView.onRemove: {
                    initAnim.stop();
                    removeAnim.start();
                }

                SequentialAnimation {
                    id: initAnim
                    running: true

                    ParallelAnimation {
                        NumberAnimation {
                            target: charItem
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: 130
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingStandard
                        }
                        NumberAnimation {
                            target: charItem
                            property: "scale"
                            from: 0
                            to: 1
                            duration: 190
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                        }
                        NumberAnimation {
                            target: charItem
                            property: "implicitWidth"
                            from: field.charBaseSize
                            to: field.charBaseSize * 1.3
                            duration: 140
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingStandard
                        }
                    }

                    PauseAnimation {
                        duration: 180
                    }

                    ParallelAnimation {
                        NumberAnimation {
                            target: charItem
                            property: "morphToCircle"
                            to: 1.0
                            duration: 200
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingEmphasized
                        }
                        NumberAnimation {
                            target: charItem
                            property: "shapeScale"
                            to: 2 / 3
                            duration: 200
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                        }
                        NumberAnimation {
                            target: charItem
                            property: "implicitWidth"
                            to: field.charBaseSize
                            duration: 160
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingStandard
                        }
                    }
                }

                SequentialAnimation {
                    id: removeAnim

                    PropertyAction {
                        target: charItem
                        property: "ListView.delayRemove"
                        value: true
                    }
                    ParallelAnimation {
                        NumberAnimation {
                            target: charItem
                            property: "opacity"
                            to: 0
                            duration: 120
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingStandard
                        }
                        NumberAnimation {
                            target: charItem
                            property: "scale"
                            to: 0.5
                            duration: 120
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingStandardAccelerate
                        }
                    }
                    PropertyAction {
                        target: charItem
                        property: "ListView.delayRemove"
                        value: false
                    }
                }

                Canvas {
                    id: shapeGlyph
                    anchors.centerIn: parent
                    width: field.charBaseSize * 1.5
                    height: width
                    scale: charItem.shapeScale
                    antialiasing: true

                    readonly property string shapeKind: field.shapeQueue[charItem.index % field.shapeQueue.length]
                    readonly property color fillColor: meoTheme.onSurface
                    readonly property real morph: charItem.morphToCircle

                    onMorphChanged: requestPaint()
                    onFillColorChanged: requestPaint()
                    Component.onCompleted: requestPaint()

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.fillStyle = fillColor;
                        const cx = width / 2;
                        const cy = height / 2;
                        const baseR = width * 0.44;
                        const steps = 48;
                        ctx.beginPath();
                        for (let i = 0; i <= steps; i++) {
                            const theta = (i / steps) * Math.PI * 2;
                            const sr = field.shapeRadiusAt(shapeKind, theta);
                            const r = baseR * (sr + (1.0 - sr) * morph);
                            const x = cx + Math.cos(theta) * r;
                            const y = cy + Math.sin(theta) * r;
                            if (i === 0) ctx.moveTo(x, y);
                            else ctx.lineTo(x, y);
                        }
                        ctx.closePath();
                        ctx.fill();
                    }
                }
            }
        }
    }

    // Caelestia-style morphing submit button (Circle -> Arrow rotated 90 deg)
    QQC2.AbstractButton {
        id: submitBtn
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 48
        height: 48
        enabled: field.enabled && field.hasInput
        hoverEnabled: true
        Accessible.name: i18nd("plasma_login", "Log In")
        onClicked: field.unlockRequested()
        Keys.onEnterPressed: clicked()
        Keys.onReturnPressed: clicked()

        background: Item {
            Canvas {
                id: submitShape
                anchors.fill: parent
                anchors.margins: 4
                rotation: field.LayoutMirroring.enabled ? -90 : 90
                scale: field.hasInput
                       ? (submitBtn.pressed ? 0.60 : submitBtn.hovered ? 0.80 : 0.70)
                       : 1.0
                antialiasing: true

                readonly property real morph: field.submitMorphProgress
                readonly property color fillColor: field.hasInput
                                                   ? meoTheme.primary
                                                   : meoTheme.surfaceContainerHigh

                onMorphChanged: requestPaint()
                onFillColorChanged: requestPaint()
                Component.onCompleted: requestPaint()

                Behavior on scale {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                    }
                }

                Behavior on fillColor {
                    ColorAnimation {
                        duration: 150
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                }

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = fillColor;
                    const cx = width / 2;
                    const cy = height / 2;
                    const baseR = width * 0.48;
                    const steps = 64;
                    ctx.beginPath();
                    for (let i = 0; i <= steps; i++) {
                        const theta = (i / steps) * Math.PI * 2;
                        const ar = field.shapeRadiusAt("Arrow", theta);
                        const r = baseR * (1.0 + (ar - 1.0) * morph);
                        const x = cx + Math.cos(theta) * r;
                        const y = cy + Math.sin(theta) * r;
                        if (i === 0) ctx.moveTo(x, y);
                        else ctx.lineTo(x, y);
                    }
                    ctx.closePath();
                    ctx.fill();
                }
            }
        }

        contentItem: Item {
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 22
                height: 22
                source: field.LayoutMirroring.enabled ? "go-previous" : "go-next"
                isMask: true
                color: meoTheme.onSurfaceVariant
                opacity: field.hasInput ? 0 : 1

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                }
            }
        }
    }
}
