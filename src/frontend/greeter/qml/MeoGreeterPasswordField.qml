/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Self-contained Material 3 pill password field for the Plasma Login greeter.
 * Credential ownership remains with the TextField and PlasmaLogin.GreeterState.
 */

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.TextField {
    id: field

    property bool showPassword: false
    property bool failed: false
    readonly property bool hasInput: text.length > 0
    readonly property real emptyFieldWidth: 296
    readonly property real filledFieldWidth: Math.min(392, parent ? Math.max(328, parent.width * 0.85) : 372)
    property alias submitButton: submitBtn

    signal unlockRequested()

    implicitWidth: hasInput ? filledFieldWidth : emptyFieldWidth
    implicitHeight: 56
    leftPadding: 54
    rightPadding: 58
    verticalAlignment: TextInput.AlignVCenter
    selectByMouse: true
    echoMode: showPassword ? TextInput.Normal : TextInput.Password
    passwordCharacter: "•"
    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                      | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText

    font.family: meoTheme.plainFont
    font.pixelSize: 16
    font.letterSpacing: (!showPassword && hasInput) ? 3 : 0
    color: meoTheme.onSurface
    placeholderTextColor: meoTheme.onSurfaceVariant
    selectionColor: Qt.alpha(meoTheme.primary, 0.28)
    selectedTextColor: meoTheme.onSurface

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

    onAccepted: unlockRequested()

    background: Rectangle {
        radius: height / 2
        color: meoTheme.surfaceContainer
        border.width: field.failed || field.activeFocus ? 2 : 1
        border.color: field.failed
                      ? meoTheme.error
                      : (field.activeFocus ? meoTheme.primary : meoTheme.outlineVariant)

        Behavior on border.color {
            ColorAnimation {
                duration: meoTheme.durationFast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: meoTheme.easingStandard
            }
        }
    }

    // Leading lock indicator when empty; visibility toggle when typing.
    Kirigami.Icon {
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        source: "object-locked"
        color: meoTheme.onSurfaceVariant
        visible: !field.hasInput
    }

    QQC2.AbstractButton {
        id: visibilityBtn
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 36
        height: 36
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
                   ? Qt.alpha(meoTheme.onSurface, 0.14)
                   : (visibilityBtn.hovered ? Qt.alpha(meoTheme.onSurface, 0.08) : "transparent")
        }

        contentItem: Item {
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 20
                height: 20
                source: field.showPassword ? "view-hidden" : "view-visible"
                color: meoTheme.onSurfaceVariant
            }
        }
    }

    QQC2.AbstractButton {
        id: submitBtn
        anchors.right: parent.right
        anchors.rightMargin: 7
        anchors.verticalCenter: parent.verticalCenter
        width: 42
        height: 42
        enabled: field.enabled
        hoverEnabled: true
        Accessible.name: i18nd("plasma_login", "Log In")
        onClicked: field.unlockRequested()
        Keys.onEnterPressed: clicked()
        Keys.onReturnPressed: clicked()

        background: Rectangle {
            radius: width / 2
            color: field.hasInput
                   ? (submitBtn.pressed ? Qt.darker(meoTheme.primary, 1.12) : meoTheme.primary)
                   : (submitBtn.hovered ? meoTheme.surfaceContainerHighest : meoTheme.surfaceContainerHigh)
            scale: submitBtn.pressed ? 0.92 : (submitBtn.hovered && field.hasInput ? 1.05 : 1.0)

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
                width: 20
                height: 20
                source: field.LayoutMirroring.enabled ? "go-previous" : "go-next"
                color: field.hasInput ? meoTheme.onPrimary : meoTheme.onSurfaceVariant
            }
        }
    }
}
