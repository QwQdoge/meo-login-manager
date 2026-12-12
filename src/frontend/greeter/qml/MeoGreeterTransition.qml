/*
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 *
 * SPDX-License-Identifier: LGPL-2.0-or-later
 *
 * Presentation-only backdrop for the greeter. It mirrors the lock screen: the
 * wallpaper stays prominent while ambient, a soft scrim deepens when the
 * credential area is revealed, and a short unlock glyph plays once the
 * authenticator reports success. It never triggers or infers authentication.
 */

import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root

    property bool expanded: false
    property bool succeeded: false

    state: succeeded ? "success" : (expanded ? "expanded" : "collapsed")

    MeoGreeterTheme {
        id: meoTheme
    }

    Rectangle {
        id: ambientScrim
        anchors.fill: parent
        color: meoTheme.scrim
        opacity: 0.06
    }

    Rectangle {
        id: scrim
        anchors.fill: parent
        opacity: 0.0
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.alpha(meoTheme.scrim, 0.16) }
            GradientStop { position: 0.55; color: Qt.alpha(meoTheme.scrim, 0.30) }
            GradientStop { position: 1.0; color: Qt.alpha(meoTheme.scrim, 0.52) }
        }
    }

    Rectangle {
        id: unlockBadge
        anchors.centerIn: parent
        width: Math.max(96, Math.min(root.width, root.height) * 0.11)
        height: width
        radius: width / 2
        color: meoTheme.successContainer
        border.width: 1
        border.color: Qt.alpha(meoTheme.success, 0.45)
        opacity: 0
        scale: 0.72

        Kirigami.Icon {
            id: unlockIcon
            anchors.centerIn: parent
            width: parent.width * 0.52
            height: width
            source: "object-unlocked"
            color: meoTheme.onSuccessContainer
        }
    }

    states: [
        State {
            name: "collapsed"
            PropertyChanges {
                target: ambientScrim
                opacity: 0.06
            }
            PropertyChanges {
                target: scrim
                opacity: 0.0
            }
            PropertyChanges {
                target: unlockBadge
                opacity: 0
                scale: 0.72
            }
        },
        State {
            name: "expanded"
            PropertyChanges {
                target: ambientScrim
                opacity: 0.0
            }
            PropertyChanges {
                target: scrim
                opacity: 1.0
            }
            PropertyChanges {
                target: unlockBadge
                opacity: 0
                scale: 0.72
            }
        },
        State {
            name: "success"
            PropertyChanges {
                target: ambientScrim
                opacity: 0.0
            }
            PropertyChanges {
                target: scrim
                opacity: 1.0
            }
            PropertyChanges {
                target: unlockBadge
                opacity: 1
                scale: 1
            }
        }
    ]

    transitions: [
        Transition {
            from: "collapsed"
            to: "expanded"

            ParallelAnimation {
                NumberAnimation {
                    target: ambientScrim
                    property: "opacity"
                    duration: meoTheme.durationSpatial
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                }
                NumberAnimation {
                    target: scrim
                    property: "opacity"
                    duration: meoTheme.durationSpatial
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                }
            }
        },
        Transition {
            from: "expanded"
            to: "collapsed"

            ParallelAnimation {
                NumberAnimation {
                    target: ambientScrim
                    property: "opacity"
                    duration: meoTheme.durationExit
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingStandard
                }
                NumberAnimation {
                    target: scrim
                    property: "opacity"
                    duration: meoTheme.durationExit
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingStandard
                }
            }
        },
        Transition {
            to: "success"

            ParallelAnimation {
                NumberAnimation {
                    target: unlockBadge
                    property: "scale"
                    duration: meoTheme.durationExit
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingEmphasized
                }
                NumberAnimation {
                    target: unlockBadge
                    property: "opacity"
                    duration: meoTheme.durationFast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: meoTheme.easingStandardDecelerate
                }
            }
        }
    ]
}
