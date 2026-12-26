/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Presentation-only clock for the Plasma Login greeter.
 * Thick, rounded Comfortaa stacked hours/minutes with date beneath.
 */

import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root

    property Item shadow: null
    property bool active: true
    property date currentTime: new Date()

    implicitWidth: Math.max(hourText.implicitWidth, minuteText.implicitWidth, dateText.implicitWidth)
    implicitHeight: glyphSize * 1.78 + dateText.implicitHeight + Kirigami.Units.largeSpacing
    opacity: active ? 1 : 0
    Accessible.role: Accessible.StaticText
    Accessible.name: i18nd("plasma_login", "Current time: %1, %2",
                           Qt.formatTime(root.currentTime, Qt.locale(), Locale.ShortFormat),
                           dateText.text)

    MeoGreeterTheme {
        id: meoTheme
    }

    Behavior on opacity {
        OpacityAnimator {
            duration: meoTheme.durationDefault
        }
    }

    readonly property real glyphSize: Math.max(Kirigami.Units.gridUnit * 5.8,
                                               Math.min(184, (root.parent ? root.parent.height : 900) * 0.19))

    Column {
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing + 4

        // Hours stacked above minutes in a plump, rounded Comfortaa face
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: -root.glyphSize * 0.14

            Text {
                id: hourText
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(root.currentTime,
                                    Qt.locale().timeFormat(Locale.ShortFormat).indexOf("AP") >= 0
                                    || Qt.locale().timeFormat(Locale.ShortFormat).indexOf("ap") >= 0 ? "h" : "HH")
                font.family: meoTheme.brandFont
                font.pixelSize: root.glyphSize
                font.weight: Font.Bold
                font.letterSpacing: -root.glyphSize * 0.02
                color: "white"
            }

            Text {
                id: minuteText
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(root.currentTime, "mm")
                font.family: meoTheme.brandFont
                font.pixelSize: root.glyphSize
                font.weight: Font.Bold
                font.letterSpacing: -root.glyphSize * 0.02
                color: "white"
            }
        }

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale().toString(root.currentTime, "ddd, MMM d")
            font.family: meoTheme.plainFont
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 3
            font.weight: Font.DemiBold
            color: Qt.alpha("white", 0.94)
        }
    }

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.currentTime = new Date()
    }
}
