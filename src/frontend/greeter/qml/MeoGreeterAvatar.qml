/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Circular user avatar for the Plasma Login greeter with dynamic M3 ring
 * and high-contrast fallback icon.
 */

import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami

Item {
    id: root

    property url source: ""
    property string displayName: ""
    property bool selected: true
    property real size: 112
    readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    MeoGreeterTheme {
        id: meoTheme
    }

    // Circular surface + dynamic accent ring
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: meoTheme.primaryContainer
        border.width: root.selected ? 2.5 : 1.5
        border.color: root.selected
                      ? Qt.alpha(meoTheme.primary, 0.92)
                      : Qt.alpha(meoTheme.outlineVariant, 0.65)
    }

    Rectangle {
        id: circleMask
        anchors.fill: parent
        anchors.margins: 3
        radius: width / 2
        visible: false
        layer.enabled: true
    }

    Item {
        id: avatarContent
        anchors.fill: parent
        anchors.margins: 3
        layer.enabled: !root.softwareRendering && avatarImage.status === Image.Ready
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: circleMask
        }

        Image {
            id: avatarImage
            anchors.fill: parent
            source: root.source
            sourceSize: Qt.size(Math.round(root.size * Screen.devicePixelRatio),
                                Math.round(root.size * Screen.devicePixelRatio))
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            visible: status === Image.Ready
        }
    }

    // High-contrast unified KDE user icon fallback when no custom face image exists
    Kirigami.Icon {
        anchors.centerIn: parent
        width: root.size * 0.46
        height: width
        source: "user-identity"
        isMask: true
        color: meoTheme.onPrimaryContainer
        visible: avatarImage.status !== Image.Ready
    }
}
