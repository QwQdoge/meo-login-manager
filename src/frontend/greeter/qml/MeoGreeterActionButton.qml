/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Self-contained Material 3 tonal pill / circular icon button for greeter actions.
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

QQC2.AbstractButton {
    id: control

    property string iconName: ""
    property bool iconOnly: text === ""
    property bool active: false

    implicitHeight: iconOnly ? 44 : 40
    implicitWidth: iconOnly ? 44 : Math.max(96, row.implicitWidth + 32)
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
        color: (control.pressed || control.active)
               ? meoTheme.primaryContainer
               : (control.hovered
                  ? Qt.alpha(meoTheme.surfaceContainerHighest, 0.94)
                  : Qt.alpha(meoTheme.surfaceContainerHigh, 0.84))
        border.width: (control.activeFocus || control.active) ? 2 : 1
        border.color: (control.activeFocus || control.active)
                      ? meoTheme.primary
                      : Qt.alpha(meoTheme.outlineVariant, 0.55)
        opacity: control.enabled ? 1.0 : 0.45
        scale: control.pressed ? 0.94 : 1.0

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
        spacing: control.iconOnly ? 0 : 8

        Item { Layout.fillWidth: control.iconOnly }

        Kirigami.Icon {
            visible: control.iconName !== ""
            source: control.iconName
            isMask: true
            Layout.preferredWidth: control.iconOnly ? 20 : 18
            Layout.preferredHeight: control.iconOnly ? 20 : 18
            Layout.alignment: Qt.AlignVCenter
            color: (control.pressed || control.active) ? meoTheme.onPrimaryContainer : meoTheme.onSurface
        }

        Text {
            visible: control.text !== ""
            text: control.text
            font.family: meoTheme.plainFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: (control.pressed || control.active) ? meoTheme.onPrimaryContainer : meoTheme.onSurface
            Layout.alignment: Qt.AlignVCenter
        }

        Item { Layout.fillWidth: control.iconOnly }
    }
}
