/*
    SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2026 MeoArch contributors

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import Qt5Compat.GraphicalEffects

import org.kde.kirigami as Kirigami
import org.kde.breeze.components as BreezeComponents
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.workspace.keyboardlayout as Keyboards

import org.kde.plasma.login as PlasmaLogin

Item {
    id: root

    // Two-page Windows-like Meo Login greeter:
    // Page 1 (Ambient): wallpaper + thick rounded Comfortaa stacked clock + date.
    // Page 2 (Login): ClamShell MeoUI avatar + M3 pill password field + bottom-right power/keyboard toolbar.
    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    Kirigami.Theme.inherit: false

    MeoGreeterTheme {
        id: meoTheme
    }

    property string notificationMessage
    property string pendingPowerAction: ""
    property bool powerMenuOpen: false

    function confirmPower(action) {
        powerMenuOpen = false;
        PlasmaLogin.GreeterState.clearPasswords();
        pendingPowerAction = action;
    }

    function executePendingPowerAction() {
        const action = root.pendingPowerAction;
        root.pendingPowerAction = "";
        if (action === "sleep") PlasmaLogin.SessionManagement.suspend();
        else if (action === "hibernate") PlasmaLogin.SessionManagement.hibernate();
        else if (action === "reboot") PlasmaLogin.SessionManagement.requestReboot(PlasmaLogin.SessionManagement.ConfirmationMode.Skip);
        else if (action === "shutdown") PlasmaLogin.SessionManagement.requestShutdown(PlasmaLogin.SessionManagement.ConfirmationMode.Skip);
    }

    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft

    KeyboardIndicator.KeyState {
        id: capsLockState
        key: Qt.Key_CapsLock
    }

    PlasmaLogin.GreeterEventFilter {
        window: root.Window.window

        onKeyPressed: {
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
            if (root.powerMenuOpen) {
                root.powerMenuOpen = false;
                return;
            }
            PlasmaLogin.GreeterState.timeoutWindow(loginScreenRoot.Window.window);
            if (Keyboards.KWinVirtualKeyboard.visible) {
                Keyboards.KWinVirtualKeyboard.active = false;
            }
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

        onPressed: mouse => {
            if (root.powerMenuOpen) {
                root.powerMenuOpen = false;
                return;
            }
            PlasmaLogin.GreeterState.activateWindow(Window.window);
        }

        onPositionChanged: {
            if (uiVisible) {
                PlasmaLogin.GreeterState.activateWindow(Window.window);
            }
        }

        // Page 1 (Ambient): stacked thick rounded clock + date
        DropShadow {
            id: clockShadow
            anchors.fill: clock
            source: clock
            visible: clock.visible
            radius: 12
            samples: 19
            spread: 0.22
            color: Qt.rgba(0, 0, 0, 0.55)
            opacity: clock.opacity
        }

        MeoGreeterClock {
            id: clock
            shadow: clockShadow
            visible: Settings.showClock && opacity > 0.001
            active: true
            opacity: 1.0 - loginScreenRoot.authReveal
            scale: 1.0 - loginScreenRoot.authReveal * 0.06
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.22 - loginScreenRoot.authReveal * 36
        }

        // Page 1 bottom unlock hint
        Column {
            id: ambientHint
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.max(44, parent.height * 0.06)
            spacing: 8
            opacity: 1.0 - loginScreenRoot.authReveal
            visible: opacity > 0.001

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 34
                height: 34
                radius: 17
                color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.65)
                border.width: 1
                border.color: Qt.alpha("white", 0.35)

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    source: "object-locked"
                    isMask: true
                    color: "white"
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: i18nd("plasma_login", "Press any key or click to sign in")
                font.family: meoTheme.plainFont
                font.pixelSize: 13
                font.weight: Font.Medium
                color: "white"
                style: Text.Outline
                styleColor: Qt.rgba(0, 0, 0, 0.45)
            }
        }

        // Page 2 top-left compact time/date pill
        Rectangle {
            id: compactClockPill
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 22
            visible: Settings.showClock && opacity > 0.001
            opacity: loginScreenRoot.authReveal
            implicitWidth: compactClockLabel.implicitWidth + 28
            implicitHeight: 36
            radius: height / 2
            color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.80)
            border.width: 1
            border.color: Qt.alpha(meoTheme.outlineVariant, 0.50)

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

        // Page 2 centered authentication stack
        QQC2.StackView {
            id: mainStack
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                bottom: footer.top
            }

            focus: true
            opacity: loginScreenRoot.authReveal
            visible: opacity > 0.001

            transform: Translate {
                y: (1.0 - loginScreenRoot.authReveal) * 26
            }

            readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software

            function showUserList() {
                if (mainStack.depth > 1) {
                    mainStack.pop();
                } else if (mainStack.currentItem !== userListComponent) {
                    mainStack.replace(userListComponent);
                }
            }

            function showUserPrompt() {
                if (mainStack.currentItem !== userPromptComponent) {
                    mainStack.push(userPromptComponent);
                }
            }

            initialItem: PlasmaLogin.GreeterState.loginState === PlasmaLogin.GreeterState.LoginState.UserList
                         ? userListComponent
                         : userPromptComponent

            Connections {
                target: PlasmaLogin.GreeterState

                function onLoginStateChanged() {
                    if (PlasmaLogin.GreeterState.loginState === PlasmaLogin.GreeterState.LoginState.UserList) {
                        mainStack.showUserList();
                    } else {
                        mainStack.showUserPrompt();
                    }
                }
            }

            Login {
                id: userListComponent
                userListModel: PlasmaLogin.UserModel
                loginScreenUiVisible: loginScreenRoot.uiVisible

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

                onLoginRequest: (username, password) => root.handleLoginRequest(username, password)

                actionItems: [
                    MeoGreeterActionButton {
                        iconName: "system-switch-user"
                        text: i18nd("plasma_login", "Other...")
                        onClicked: PlasmaLogin.GreeterState.loginState = PlasmaLogin.GreeterState.LoginState.UserPrompt
                        visible: !userListComponent.showUsernamePrompt
                    }
                ]
            }

            readonly property real zoomFactor: 1.08

            popEnter: Transition {
                ScaleAnimator {
                    from: mainStack.zoomFactor
                    to: 1
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
                OpacityAnimator {
                    from: 0
                    to: 1
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
            }

            popExit: Transition {
                ScaleAnimator {
                    from: 1
                    to: 1 / mainStack.zoomFactor
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
                OpacityAnimator {
                    from: 1
                    to: 0
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
            }

            pushEnter: Transition {
                ScaleAnimator {
                    from: 1 / mainStack.zoomFactor
                    to: 1
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
                OpacityAnimator {
                    from: 0
                    to: 1
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
            }

            pushExit: Transition {
                ScaleAnimator {
                    from: 1
                    to: mainStack.zoomFactor
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
                OpacityAnimator {
                    from: 1
                    to: 0
                    duration: meoTheme.durationDefault
                    easing.type: Easing.OutCubic
                }
            }
        }

        Component {
            id: userPromptComponent

            Login {
                showUserList: false
                loginScreenUiVisible: loginScreenRoot.uiVisible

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

                onLoginRequest: (username, password) => root.handleLoginRequest(username, password)

                actionItems: [
                    MeoGreeterActionButton {
                        iconName: "system-user-list"
                        text: i18nd("plasma_login", "List Users")
                        onClicked: PlasmaLogin.GreeterState.loginState = PlasmaLogin.GreeterState.LoginState.UserList
                    }
                ]
            }
        }

        // Page 2 Footer:
        // Left: Session selector + Battery
        // Right: Keyboard + Power icon button (opens popup with Sleep / Hibernate / Restart / Shut Down)
        RowLayout {
            id: footer
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 22
            spacing: 10

            opacity: loginScreenRoot.authReveal
            visible: opacity > 0.001

            // Bottom-left: Desktop session pill (when >1 session exists)
            Rectangle {
                visible: sessionButton.visible
                implicitWidth: sessionButton.implicitWidth + 16
                implicitHeight: Math.max(42, sessionButton.implicitHeight + 8)
                radius: height / 2
                color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.84)
                border.width: 1
                border.color: Qt.alpha(meoTheme.outlineVariant, 0.55)

                SessionButton {
                    id: sessionButton
                    anchors.centerIn: parent
                    onActivated: {
                        userListComponent.mainPasswordBox.forceActiveFocus();
                    }
                }
            }

            // Bottom-left: Battery indicator (when present)
            Rectangle {
                visible: batteryIndicator.visible
                implicitWidth: batteryIndicator.implicitWidth + 20
                implicitHeight: Math.max(42, batteryIndicator.implicitHeight + 8)
                radius: height / 2
                color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.84)
                border.width: 1
                border.color: Qt.alpha(meoTheme.outlineVariant, 0.55)

                BreezeComponents.Battery {
                    id: batteryIndicator
                    anchors.centerIn: parent
                }
            }

            Item {
                Layout.fillWidth: true
            }

            // Bottom-right: Keyboard layout switcher (when multiple layouts exist)
            Rectangle {
                visible: keyboardLayoutButton.visible
                implicitWidth: keyboardLayoutButton.implicitWidth + 14
                implicitHeight: 44
                radius: height / 2
                color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.84)
                border.width: 1
                border.color: Qt.alpha(meoTheme.outlineVariant, 0.55)

                KeyboardButton {
                    id: keyboardLayoutButton
                    anchors.centerIn: parent
                }
            }

            // Bottom-right: Virtual keyboard toggle button (icon-only circle)
            MeoGreeterActionButton {
                id: virtualKeyboardButton
                iconName: "input-keyboard-virtual"
                text: ""
                iconOnly: true
                active: Keyboards.KWinVirtualKeyboard.visible
                visible: Keyboards.KWinVirtualKeyboard.available
                Accessible.name: i18nd("plasma_login", "Virtual Keyboard")
                onClicked: {
                    root.powerMenuOpen = false;
                    Keyboards.KWinVirtualKeyboard.active = !Keyboards.KWinVirtualKeyboard.active;
                }
            }

            // Bottom-right: Single Power icon button
            MeoGreeterActionButton {
                id: powerMenuButton
                iconName: "system-shutdown"
                text: ""
                iconOnly: true
                active: root.powerMenuOpen
                visible: PlasmaLogin.SessionManagement.canSuspend
                         || PlasmaLogin.SessionManagement.canHibernate
                         || PlasmaLogin.SessionManagement.canReboot
                         || PlasmaLogin.SessionManagement.canShutdown
                Accessible.name: i18nd("plasma_login", "Power options")
                onClicked: root.powerMenuOpen = !root.powerMenuOpen
            }
        }

        // Bottom-right floating Power menu (Sleep / Hibernate / Restart / Shut Down)
        Rectangle {
            id: powerMenuPopup
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.bottom: footer.top
            anchors.bottomMargin: 10
            width: 210
            implicitHeight: powerMenuColumn.implicitHeight + 16
            radius: 22
            color: Qt.alpha(meoTheme.surfaceContainerHigh, 0.96)
            border.width: 1
            border.color: Qt.alpha(meoTheme.outlineVariant, 0.60)
            visible: loginScreenRoot.uiVisible && root.powerMenuOpen
            z: 8

            ColumnLayout {
                id: powerMenuColumn
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                MeoGreeterActionButton {
                    Layout.fillWidth: true
                    iconName: "system-suspend"
                    text: i18ndc("plasma_login", "Suspend to RAM", "Sleep")
                    visible: PlasmaLogin.SessionManagement.canSuspend
                    onClicked: root.confirmPower("sleep")
                }

                MeoGreeterActionButton {
                    Layout.fillWidth: true
                    iconName: "system-hibernate"
                    text: i18ndc("plasma_login", "Suspend to disk", "Hibernate")
                    visible: PlasmaLogin.SessionManagement.canHibernate
                    onClicked: root.confirmPower("hibernate")
                }

                MeoGreeterActionButton {
                    Layout.fillWidth: true
                    iconName: "system-reboot"
                    text: i18nd("plasma_login", "Restart")
                    visible: PlasmaLogin.SessionManagement.canReboot
                    onClicked: root.confirmPower("reboot")
                }

                MeoGreeterActionButton {
                    Layout.fillWidth: true
                    iconName: "system-shutdown"
                    text: i18nd("plasma_login", "Shut Down")
                    visible: PlasmaLogin.SessionManagement.canShutdown
                    onClicked: root.confirmPower("shutdown")
                }
            }
        }
    }

    // Meo-styled modal power confirmation overlay
    Rectangle {
        id: powerConfirmationOverlay
        anchors.fill: parent
        color: Qt.alpha(meoTheme.scrim, 0.50)
        visible: root.pendingPowerAction !== ""
        z: 12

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
            border.color: Qt.alpha(meoTheme.outlineVariant, 0.55)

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

    function handleLoginRequest(username, password) {
        root.notificationMessage = "";
        PlasmaLogin.GreeterState.handleLoginRequest(username, password);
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
            root.powerMenuOpen = false;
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
