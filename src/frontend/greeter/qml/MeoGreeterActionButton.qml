/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Self-contained Material 3 tonal pill button for greeter actions.
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

QQC2.AbstractButton {
    id: control

    property string iconName: ""

    implicitHeight: 40
    implicitWidth: Math.max(96, row.implicitWidth + 32)
    hoverEnabled: true
    focusPolicy: Qt.TabFocus

    Accessible.role: Accessible.Button
    Accessible.name: control.text

    MeoGreeterTheme {
        id: meoTheme
    }

    Keys.onEnterPressed: control.clicked()
    Keys.onReturnPressed: control.clicked()
    Keys.onSpacePressed: control.clicked()

    background: Rectangle {
        radius: height / 2
        color: control.pressed
               ? meoTheme.primaryContainer
               : (control.hovered ? meoTheme.surfaceContainerHighest : meoTheme.surfaceContainerHigh)
        border.width: control.activeFocus ? 2 : 1
        border.color: control.activeFocus ? meoTheme.primary : Qt.alpha(meoTheme.outlineVariant, 0.65)
        opacity: control.enabled ? 0.94 : 0.48
        scale: control.pressed ? 0.96 : 1.0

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

    contentItem: RowLayout {
        id: row
        spacing: 8

        Kirigami.Icon {
            visible: control.iconName !== ""
            source: control.iconName
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            Layout.alignment: Qt.AlignVCenter
            color: control.pressed ? meoTheme.onPrimaryContainer : meoTheme.onSurface
        }

        Text {
            visible: control.text !== ""
            text: control.text
            font.family: meoTheme.plainFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: control.pressed ? meoTheme.onPrimaryContainer : meoTheme.onSurface
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
