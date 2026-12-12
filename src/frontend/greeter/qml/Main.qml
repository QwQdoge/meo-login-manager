/*
 * SPDX-FileCopyrightText: Oliver Beard
 * SPDX-FileCopyrightText: David Edmundson
 *
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import Qt5Compat.GraphicalEffects

import org.kde.kirigami as Kirigami
import org.kde.breeze.components as BreezeComponents
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator

import org.kde.plasma.login as PlasmaLogin

Item {
    id: root
    anchors.fill: parent

    // If we're using software rendering, draw outlines instead of shadows
    // See https://bugs.kde.org/show_bug.cgi?id=398317
    readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software

    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    Kirigami.Theme.inherit: false

    MeoGreeterTheme {
        id: meoTheme
    }

    property string notificationMessage
    property string pendingPowerAction: ""

    function confirmPower(action) {
        PlasmaLogin.GreeterState.clearPasswords()
        pendingPowerAction = action
    }

    function executePendingPowerAction() {
        const action = root.pendingPowerAction
        root.pendingPowerAction = ""
        if (action === "sleep") PlasmaLogin.SessionManagement.suspend()
        else if (action === "hibernate") PlasmaLogin.SessionManagement.hibernate()
        else if (action === "reboot") PlasmaLogin.SessionManagement.requestReboot(PlasmaLogin.SessionManagement.ConfirmationMode.Skip)
        else if (action === "shutdown") PlasmaLogin.SessionManagement.requestShutdown(PlasmaLogin.SessionManagement.ConfirmationMode.Skip)
    }

    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    KeyboardIndicator.KeyState {
        id: capsLockState
        key: Qt.Key_CapsLock
    }

    PlasmaLogin.GreeterEventFilter {
        window: root.Window.window

        onKeyPressed: {
            // callLater, as otherwise 'enter' key press would arrive after waking
            // and the uiVisible check would pass and a login attempt would be made.
            // Also clear any wake keystroke so pressing Space/letters to reveal the
            // form does not type an accidental character into the password field.
            const wasHidden = !loginScreenRoot.uiVisible;
            Qt.callLater(() => {
                PlasmaLogin.GreeterState.activateWindow(loginScreenRoot.Window.window);
                if (wasHidden) {
                    PlasmaLogin.GreeterState.clearPasswords();
                }
            });
        }

        onEscapeKeyPressed: {
            if (root.pendingPowerAction !== "") {
                root.pendingPowerAction = "";
                return;
            }
            PlasmaLogin.GreeterState.timeoutWindow(loginScreenRoot.Window.window);
            /*
-            if (inputPanel.keyboardActive) {
-                inputPanel.showHide();
-            }
-            */
            PlasmaLogin.GreeterState.clearPasswords();
        }
    }

    MouseArea {
        id: loginScreenRoot
        anchors.fill: parent

        hoverEnabled: true

        property bool uiVisible: PlasmaLogin.GreeterState.activeWindow === Window.window
        property real authReveal: uiVisible ? 1.0 : 0.0

        Behavior on authReveal {
            NumberAnimation {
                duration: loginScreenRoot.uiVisible ? meoTheme.durationSpatial : meoTheme.durationExit
                easing.type: Easing.BezierSpline
                easing.bezierCurve: loginScreenRoot.uiVisible
                                    ? meoTheme.easingEmphasizedDecelerate
                                    : meoTheme.easingStandard
            }
        }

        cursorShape: uiVisible ? Qt.ArrowCursor : Qt.BlankCursor

        onPressed: PlasmaLogin.GreeterState.activateWindow(Window.window);
        onPositionChanged: PlasmaLogin.GreeterState.activateWindow(Window.window);

        DropShadow {
            id: clockShadow
            anchors.fill: clock
            source: clock
            visible: !softwareRendering && clock.visible
            radius: 7
            verticalOffset: 0.8
            samples: 15
            spread: 0.2
            color: Qt.rgba(0, 0, 0, 0.7)
            opacity: clock.opacity
        }

        MeoGreeterClock {
            id: clock
            shadow: clockShadow
            visible: Settings.showClock && opacity > 0.001
            active: true
            opacity: 1.0 - loginScreenRoot.authReveal
            scale: 1.0 - loginScreenRoot.authReveal * 0.055
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.max(32, (parent.height - height) * 0.40 - loginScreenRoot.authReveal * 28)
        }

        // Compact top-left clock shown once the credential surface reveals,
        // matching the lock screen's non-colliding time indicator.
        Rectangle {
            id: compactTopClock
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: 24
            anchors.topMargin: 18
            implicitWidth: compactClockLabel.implicitWidth + 24
            implicitHeight: compactClockLabel.implicitHeight + 12
            radius: height / 2
            color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.72)
            border.width: 1
            border.color: Qt.alpha(meoTheme.outlineVariant, 0.4)
            visible: Settings.showClock && opacity > 0.001
            opacity: loginScreenRoot.authReveal

            Text {
                id: compactClockLabel
                anchors.centerIn: parent
                text: Qt.formatTime(clock.currentTime, Qt.locale(), Locale.ShortFormat)
                      + "  ·  "
                      + Qt.locale().toString(clock.currentTime, "ddd, MMM d")
                font.family: meoTheme.plainFont
                font.pixelSize: 13
                font.weight: Font.Medium
                color: meoTheme.onSurface
            }
        }

        // Ambient hint: lock glyph and a single line, hidden once the
        // credential area is revealed.
        Column {
            id: ambientHint
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.max(Kirigami.Units.gridUnit * 2, parent.height * 0.045)
            spacing: Kirigami.Units.largeSpacing
            opacity: 1.0 - loginScreenRoot.authReveal
            visible: opacity > 0.001

            Kirigami.Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Kirigami.Units.iconSizes.medium
                height: width
                source: "system-lock-screen"
                color: "white"
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: i18nd("plasma_login", "Press any key or click to sign in")
                font.family: meoTheme.plainFont
                color: "white"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                font.weight: Font.Medium
                style: Text.Outline
                styleColor: Qt.rgba(0, 0, 0, 0.35)
            }
        }

        QQC2.StackView {
            id: mainStack
            anchors.left: parent.left
            anchors.right: parent.right
            height: Math.min(root.height - 112, 480)
            y: (root.height - height) * 0.5 + (1.0 - loginScreenRoot.authReveal) * 36
            scale: 0.94 + loginScreenRoot.authReveal * 0.06
            transformOrigin: Item.Center

            hoverEnabled: true
            focus: loginScreenRoot.uiVisible
            enabled: loginScreenRoot.uiVisible
            visible: opacity > 0.001
            opacity: loginScreenRoot.authReveal

            Connections {
                target: PlasmaLogin.GreeterState

                function onLoginStateChanged() {
                    switch (PlasmaLogin.GreeterState.loginState) {
                        case PlasmaLogin.GreeterState.LoginState.UserList:
                            if (mainStack.depth !== 2) { return; /* already showing user list */ }
                            mainStack.pop();
                            return;
                        case PlasmaLogin.GreeterState.LoginState.UserPrompt:
                            if (mainStack.depth !== 1) { return; /* already showing user prompt */ }
                            mainStack.push(userPromptComponent);
                            return;
                        default:
                            console.warn("Cannot synchronize login state:", PlasmaLogin.GreeterState.loginState);
                    }
                }
            }

            initialItem: Login {
                id: userListComponent
                userListModel: PlasmaLogin.UserModel
                loginScreenUiVisible: loginScreenRoot.uiVisible
                userListCurrentIndex: {
                    // indexOfData will return -1 if passed an empty string, which these are by default
                    let preselectedUserIndex = PlasmaLogin.UserModel.indexOfData(PlasmaLogin.Settings.preselectedUser, PlasmaLogin.UserModel.NameRole);
                    let lastLoggedInUserIndex = PlasmaLogin.UserModel.indexOfData(PlasmaLogin.StateConfig.lastLoggedInUser, PlasmaLogin.UserModel.NameRole);

                    if (preselectedUserIndex != -1) {
                        return preselectedUserIndex;
                    } else if (lastLoggedInUserIndex != -1) {
                        return lastLoggedInUserIndex;
                    } else {
                        return 0;
                    }
                }

                showUserList: !PlasmaLogin.GreeterState.beyondUserLimit

                notificationMessage: {
                    const parts = [];
                    if (capsLockState.locked) {
                        parts.push(i18nd("plasma_login", "Caps Lock is on"));
                    }
                    if (root.notificationMessage) {
                        parts.push(root.notificationMessage);
                    }
                    return parts.join(" • ");
                }

                //actionItemsVisible: !inputPanel.keyboardActive
                actionItems: [
                    MeoGreeterActionButton {
                        iconName: "system-hibernate"
                        text: i18ndc("plasma_login", "Suspend to disk", "Hibernate")
                        visible: PlasmaLogin.SessionManagement.canHibernate
                        onClicked: root.confirmPower("hibernate")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-suspend"
                        text: i18ndc("plasma_login", "Suspend to RAM", "Sleep")
                        visible: PlasmaLogin.SessionManagement.canSuspend
                        onClicked: root.confirmPower("sleep")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-reboot"
                        text: i18nd("plasma_login", "Restart")
                        visible: PlasmaLogin.SessionManagement.canReboot
                        onClicked: root.confirmPower("reboot")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-shutdown"
                        text: i18nd("plasma_login", "Shut Down")
                        visible: PlasmaLogin.SessionManagement.canShutdown
                        onClicked: root.confirmPower("shutdown")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-user-prompt"
                        text: i18ndc("plasma_login", "For switching to a username and password prompt", "Other…")
                        onClicked: PlasmaLogin.GreeterState.loginState = PlasmaLogin.GreeterState.LoginState.UserPrompt
                        visible: !userListComponent.showUsernamePrompt
                    }]

                onLoginRequest: (username, password) => root.handleLoginRequest(username, password, sessionButton.currentSessionType, sessionButton.currentSessionFileName)
            }

            readonly property real zoomFactor: 1.08

            popEnter: Transition {
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        from: mainStack.zoomFactor
                        to: 1
                        duration: meoTheme.durationSpatial
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                    }
                    NumberAnimation {
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: meoTheme.durationDefault
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandardDecelerate
                    }
                }
            }

            popExit: Transition {
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        from: 1
                        to: 1 / mainStack.zoomFactor
                        duration: meoTheme.durationExit
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                    NumberAnimation {
                        property: "opacity"
                        from: 1
                        to: 0
                        duration: meoTheme.durationFast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                }
            }

            pushEnter: Transition {
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        from: 1 / mainStack.zoomFactor
                        to: 1
                        duration: meoTheme.durationSpatial
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                    }
                    NumberAnimation {
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: meoTheme.durationDefault
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandardDecelerate
                    }
                }
            }

            pushExit: Transition {
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        from: 1
                        to: mainStack.zoomFactor
                        duration: meoTheme.durationExit
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                    NumberAnimation {
                        property: "opacity"
                        from: 1
                        to: 0
                        duration: meoTheme.durationFast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                }
            }
        }

        Component {
            id: userPromptComponent

            Login {
                showUsernamePrompt: true
                loginScreenUiVisible: loginScreenRoot.uiVisible
                fontSize: Kirigami.Theme.defaultFont.pointSize + 2

                notificationMessage: {
                    const parts = [];
                    if (capsLockState.locked) {
                        parts.push(i18nd("plasma_login", "Caps Lock is on"));
                    }
                    if (root.notificationMessage) {
                        parts.push(root.notificationMessage);
                    }
                    return parts.join(" • ");
                }

                // using a model rather than a QObject list to avoid QTBUG-75900
                userListModel: ListModel {
                    ListElement {
                        realName: ""
                        icon: ""
                    }
                    Component.onCompleted: {
                        // as we can't bind inside ListElement
                        setProperty(0, "realName", i18nd("plasma_login", "Type in Username and Password"));
                        setProperty(0, "icon", Qt.resolvedUrl(".face.icon").toString());
                    }
                }

                onLoginRequest: (username, password) => root.handleLoginRequest(username, password, sessionButton.currentSessionType, sessionButton.currentSessionFileName)

                //actionItemsVisible: !inputPanel.keyboardActive
                actionItems: [
                    MeoGreeterActionButton {
                        iconName: "system-hibernate"
                        text: i18ndc("plasma_login", "Suspend to disk", "Hibernate")
                        visible: PlasmaLogin.SessionManagement.canHibernate
                        onClicked: root.confirmPower("hibernate")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-suspend"
                        text: i18ndc("plasma_login", "Suspend to RAM", "Sleep")
                        visible: PlasmaLogin.SessionManagement.canSuspend
                        onClicked: root.confirmPower("sleep")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-reboot"
                        text: i18nd("plasma_login", "Restart")
                        visible: PlasmaLogin.SessionManagement.canReboot
                        onClicked: root.confirmPower("reboot")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-shutdown"
                        text: i18nd("plasma_login", "Shut Down")
                        visible: PlasmaLogin.SessionManagement.canShutdown
                        onClicked: root.confirmPower("shutdown")
                    },
                    MeoGreeterActionButton {
                        iconName: "system-user-list"
                        text: i18nd("plasma_login", "List Users")
                        onClicked: PlasmaLogin.GreeterState.loginState = PlasmaLogin.GreeterState.LoginState.UserList
                    }
                ]
            }
        }

        RowLayout {
            id: footer
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 18

            spacing: 10

            opacity: loginScreenRoot.authReveal
            visible: opacity > 0.001

            /* Virtual keyboard & Session pills */
            Rectangle {
                visible: keyboardButton.visible || sessionButton.visible
                implicitWidth: sessionControlsRow.implicitWidth + 16
                implicitHeight: Math.max(keyboardButton.implicitHeight, sessionButton.implicitHeight) + 8
                radius: height / 2
                color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.78)
                border.width: 1
                border.color: Qt.alpha(meoTheme.outlineVariant, 0.45)

                RowLayout {
                    id: sessionControlsRow
                    anchors.centerIn: parent
                    spacing: 4

                    KeyboardButton {
                        id: keyboardButton
                    }

                    SessionButton {
                        id: sessionButton

                        onSessionChanged: {
                            userListComponent.mainPasswordBox.forceActiveFocus();
                        }

                        Layout.fillHeight: true
                        containmentMask: Item {
                            parent: sessionButton
                            anchors.fill: parent
                            anchors.leftMargin: 0
                            anchors.bottomMargin: -footer.anchors.margins
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Rectangle {
                implicitWidth: batteryIndicator.implicitWidth + 20
                implicitHeight: Math.max(36, batteryIndicator.implicitHeight + 8)
                radius: height / 2
                visible: batteryIndicator.visible
                color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.78)
                border.width: 1
                border.color: Qt.alpha(meoTheme.outlineVariant, 0.45)

                BreezeComponents.Battery {
                    id: batteryIndicator
                    anchors.centerIn: parent
                }
            }
        }
    }

    // Meo-styled modal power confirmation overlay
    Rectangle {
        id: powerConfirmationOverlay
        anchors.fill: parent
        color: Qt.alpha(meoTheme.scrim, 0.48)
        visible: root.pendingPowerAction !== ""
        z: 10

        MouseArea {
            anchors.fill: parent
            onClicked: root.pendingPowerAction = ""
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width - 48, 360)
            implicitHeight: dialogColumn.implicitHeight + 48
            radius: 28
            color: meoTheme.surfaceContainerHigh
            border.width: 1
            border.color: Qt.alpha(meoTheme.outlineVariant, 0.5)

            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                id: dialogColumn
                anchors.fill: parent
                anchors.margins: 24
                spacing: 16

                Text {
                    Layout.fillWidth: true
                    text: root.pendingPowerAction === "sleep" ? i18nd("plasma_login", "Sleep")
                         : root.pendingPowerAction === "hibernate" ? i18nd("plasma_login", "Hibernate")
                         : root.pendingPowerAction === "reboot" ? i18nd("plasma_login", "Restart")
                         : i18nd("plasma_login", "Shut Down")
                    font.family: meoTheme.plainFont
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    color: meoTheme.onSurface
                }

                Text {
                    Layout.fillWidth: true
                    text: i18nd("plasma_login", "Confirm this power action?")
                    font.family: meoTheme.plainFont
                    font.pixelSize: 14
                    color: meoTheme.onSurfaceVariant
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    spacing: 10

                    Item { Layout.fillWidth: true }

                    MeoGreeterActionButton {
                        text: i18nd("plasma_login", "Cancel")
                        onClicked: root.pendingPowerAction = ""
                    }

                    QQC2.AbstractButton {
                        implicitHeight: 40
                        implicitWidth: Math.max(96, confirmText.implicitWidth + 32)
                        hoverEnabled: true
                        onClicked: root.executePendingPowerAction()

                        background: Rectangle {
                            radius: height / 2
                            color: meoTheme.primary
                        }

                        contentItem: Text {
                            id: confirmText
                            text: i18nd("plasma_login", "Continue")
                            font.family: meoTheme.plainFont
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: meoTheme.onPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }

    function handleLoginRequest(username, password, sessionType, sessionFileName) {
        root.notificationMessage = "";
        // GreeterState handles updating stateconfig with user/session of successful login
        PlasmaLogin.GreeterState.handleLoginRequest(username, password, sessionType, sessionFileName);
    }

    Connections {
        target: PlasmaLogin.Authenticator

        function onLoginFailed() {
            notificationMessage = i18nd("plasma_login", "Login Failed");

            footer.enabled = true;
            mainStack.enabled = true;
            userListComponent.userList.opacity = 1;
        }

        function onLoginSucceeded() {
            mainStack.opacity = 0;
            footer.opacity = 0;
        }
    }

    onNotificationMessageChanged: {
        if (notificationMessage) {
            notificationResetTimer.start();
        }
    }

    Timer {
        id: notificationResetTimer
        interval: 3000
        onTriggered: notificationMessage = ""
    }
}
