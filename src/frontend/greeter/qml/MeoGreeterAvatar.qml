/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * System-unified MeoUI ClamShell-shaped avatar for the Plasma Login greeter.
 * Mirrors MeoUI's MeoAvatar (variant: "ClamShell") without depending on a
 * logged-in user's QML runtime.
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

    function drawClamShellPath(ctx, w, h, inset) {
        const x0 = inset;
        const y0 = inset;
        const rw = Math.max(1, w - inset * 2);
        const rh = Math.max(1, h - inset * 2);
        // Smooth rounded hexagon (MeoUI ClamShell proportions)
        const pts = [
            { x: x0 + rw * 0.22, y: y0 + rh * 0.14 },
            { x: x0 + rw * 0.78, y: y0 + rh * 0.14 },
            { x: x0 + rw * 0.96, y: y0 + rh * 0.50 },
            { x: x0 + rw * 0.78, y: y0 + rh * 0.86 },
            { x: x0 + rw * 0.22, y: y0 + rh * 0.86 },
            { x: x0 + rw * 0.04, y: y0 + rh * 0.50 }
        ];
        const rounding = 0.42;
        const n = pts.length;
        ctx.beginPath();
        for (let i = 0; i < n; i++) {
            const prev = pts[(i - 1 + n) % n];
            const curr = pts[i];
            const next = pts[(i + 1) % n];
            const startX = curr.x + (prev.x - curr.x) * rounding;
            const startY = curr.y + (prev.y - curr.y) * rounding;
            const endX = curr.x + (next.x - curr.x) * rounding;
            const endY = curr.y + (next.y - curr.y) * rounding;
            if (i === 0) {
                ctx.moveTo(startX, startY);
            } else {
                ctx.lineTo(startX, startY);
            }
            ctx.quadraticCurveTo(curr.x, curr.y, endX, endY);
        }
        ctx.closePath();
    }

    // Background ClamShell surface + dynamic accent border
    Canvas {
        id: shapeSurface
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            root.drawClamShellPath(ctx, width, height, 2);
            ctx.fillStyle = meoTheme.primaryContainer;
            ctx.fill();
            ctx.lineWidth = root.selected ? 2.5 : 1.5;
            ctx.strokeStyle = root.selected
                              ? Qt.alpha(meoTheme.primary, 0.92)
                              : Qt.alpha(meoTheme.outlineVariant, 0.65);
            ctx.stroke();
        }
        Connections {
            target: meoTheme
            function onPrimaryChanged() { shapeSurface.requestPaint(); }
            function onPrimaryContainerChanged() { shapeSurface.requestPaint(); }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    // Alpha mask for clipping user face images cleanly into the ClamShell silhouette
    Canvas {
        id: shapeMask
        anchors.fill: parent
        visible: false
        antialiasing: true
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            root.drawClamShellPath(ctx, width, height, 3);
            ctx.fillStyle = "#ffffff";
            ctx.fill();
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    Item {
        id: avatarContent
        anchors.fill: parent
        layer.enabled: !root.softwareRendering && avatarImage.status === Image.Ready
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: shapeMask
        }

        Image {
            id: avatarImage
            anchors.fill: parent
            anchors.margins: 3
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
        width: root.size * 0.44
        height: width
        source: "user-identity"
        isMask: true
        color: meoTheme.onPrimaryContainer
        visible: avatarImage.status !== Image.Ready
    }
}
