/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Self-contained Material 3 expressive pill password field matching
 * MeoLockScreenPasswordField.qml (64px pill, expressive M3 geometric
 * password mask shapes, and morphing primary submit button).
 */

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.TextField {
    id: field

    property bool showPassword: false
    property bool failed: false
    readonly property bool hasInput: text.length > 0
    readonly property var maskShapes: [
        "Slanted", "Arch", "Fan", "Arrow", "SemiCircle", "Triangle",
        "Diamond", "ClamShell", "Pentagon", "Gem", "Sunny",
        "Cookie4Sided", "Ghostish", "SoftBurst"
    ]
    readonly property real maskShapeSize: 18
    readonly property real emptyFieldWidth: 304
    readonly property real filledFieldWidth: Math.min(480,
                                                      Math.max(360,
                                                               parent ? parent.width * 0.8 : 480))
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
            duration: meoTheme.durationSpatial
            easing.type: Easing.BezierSpline
            easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
        }
    }

    onAccepted: {
        if (hasInput) {
            unlockRequested();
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
                duration: meoTheme.durationFast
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

    // Expressive M3 geometric shape mask (count-only, matching MeoLockScreenPasswordField)
    Item {
        id: expressivePasswordMask
        anchors.left: parent.left
        anchors.leftMargin: field.leftPadding
        anchors.right: parent.right
        anchors.rightMargin: field.rightPadding
        anchors.verticalCenter: parent.verticalCenter
        height: Math.max(32, field.maskShapeSize * 1.6)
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

            add: Transition {
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        from: 0.35
                        to: 1.0
                        duration: meoTheme.durationFast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                    }
                    NumberAnimation {
                        property: "opacity"
                        from: 0.0
                        to: 1.0
                        duration: meoTheme.durationFast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                }
            }

            remove: Transition {
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        to: 0.55
                        duration: 140
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandardAccelerate
                    }
                    NumberAnimation {
                        property: "opacity"
                        to: 0.0
                        duration: 140
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                }
            }

            delegate: Item {
                required property int index

                width: field.maskShapeSize * 1.35
                height: maskList.height

                Canvas {
                    id: shapeGlyph
                    anchors.centerIn: parent
                    width: field.maskShapeSize
                    height: field.maskShapeSize
                    rotation: (index % 2 === 0 ? -1 : 1) * (index % 4) * 7
                    antialiasing: true

                    readonly property string shapeKind: field.maskShapes[index % field.maskShapes.length]
                    readonly property color fillColor: meoTheme.onSurface

                    onFillColorChanged: requestPaint()
                    Component.onCompleted: requestPaint()

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.fillStyle = fillColor;
                        const cx = width / 2;
                        const cy = height / 2;
                        const r = width * 0.44;

                        function drawPoly(sides, rotOffset, starRatio) {
                            ctx.beginPath();
                            const total = starRatio > 0 ? sides * 2 : sides;
                            for (let i = 0; i < total; i++) {
                                const rad = (starRatio > 0 && i % 2 === 1) ? r * starRatio : r;
                                const a = rotOffset + (i / total) * Math.PI * 2;
                                const x = cx + Math.cos(a) * rad;
                                const y = cy + Math.sin(a) * rad;
                                if (i === 0) ctx.moveTo(x, y);
                                else ctx.lineTo(x, y);
                            }
                            ctx.closePath();
                            ctx.fill();
                        }

                        switch (shapeKind) {
                        case "Triangle":
                            drawPoly(3, -Math.PI / 2, 0);
                            break;
                        case "Diamond":
                            drawPoly(4, -Math.PI / 2, 0);
                            break;
                        case "Pentagon":
                            drawPoly(5, -Math.PI / 2, 0);
                            break;
                        case "ClamShell":
                        case "Gem":
                            drawPoly(6, 0, 0);
                            break;
                        case "Cookie4Sided":
                            drawPoly(4, Math.PI / 4, 0.72);
                            break;
                        case "Sunny":
                        case "SoftBurst":
                            drawPoly(8, -Math.PI / 2, 0.72);
                            break;
                        case "SemiCircle":
                        case "Arch":
                            ctx.beginPath();
                            ctx.arc(cx, cy + r * 0.15, r, Math.PI, 0, false);
                            ctx.lineTo(cx + r, cy + r * 0.75);
                            ctx.lineTo(cx - r, cy + r * 0.75);
                            ctx.closePath();
                            ctx.fill();
                            break;
                        case "Slanted":
                            ctx.beginPath();
                            ctx.moveTo(cx - r * 0.55, cy - r * 0.85);
                            ctx.lineTo(cx + r * 0.95, cy - r * 0.85);
                            ctx.lineTo(cx + r * 0.55, cy + r * 0.85);
                            ctx.lineTo(cx - r * 0.95, cy + r * 0.85);
                            ctx.closePath();
                            ctx.fill();
                            break;
                        case "Arrow":
                            ctx.beginPath();
                            ctx.moveTo(cx, cy - r);
                            ctx.lineTo(cx + r * 0.92, cy + r * 0.85);
                            ctx.lineTo(cx, cy + r * 0.35);
                            ctx.lineTo(cx - r * 0.92, cy + r * 0.85);
                            ctx.closePath();
                            ctx.fill();
                            break;
                        default:
                            ctx.beginPath();
                            ctx.arc(cx, cy, r * 0.88, 0, Math.PI * 2);
                            ctx.fill();
                            break;
                        }
                    }
                }
            }
        }
    }

    // Trailing submit button (48x48, matching MeoLockScreenPasswordField)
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

        background: Rectangle {
            radius: field.hasInput ? 16 : width / 2
            color: field.hasInput
                   ? (submitBtn.pressed ? Qt.darker(meoTheme.primary, 1.12) : meoTheme.primary)
                   : meoTheme.surfaceContainerHigh
            scale: field.hasInput
                   ? (submitBtn.pressed ? 0.88 : (submitBtn.hovered ? 1.06 : 0.96))
                   : 1.0

            Behavior on radius {
                NumberAnimation {
                    duration: meoTheme.durationDefault
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingEmphasized
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: meoTheme.durationFast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingStandard
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: meoTheme.durationFast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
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
                color: field.hasInput ? meoTheme.onPrimary : meoTheme.onSurfaceVariant
            }
        }
    }
}
