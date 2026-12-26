/*
 * SPDX-FileCopyrightText: Oliver Beard
 * SPDX-FileCopyrightText: David Edmundson
 * SPDX-FileCopyrightText: 2026 MeoArch contributors
 *
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami
import org.kde.plasma.login as PlasmaLogin

FocusScope {
    id: root

    property Item mainPasswordBox: passwordBox
    property bool showUsernamePrompt: !showUserList
    property bool loginScreenUiVisible: false
    property real fontSize: Kirigami.Theme.defaultFont.pointSize
    property int visibleBoundary: mapFromItem(passwordBox, 0, 0).y + passwordBox.height + Kirigami.Units.smallSpacing

    property alias userListModel: userListView.model
    property alias userListCurrentIndex: userListView.currentIndex
    property bool showUserList: true
    property alias userList: userListView
    property string notificationMessage: ""
    property alias actionItems: actionItemsLayout.children
    property alias actionItemsVisible: actionItemsLayout.visible
    property bool authenticationFailed: false
    property int failedAttempts: 0
    property bool rateLimited: false

    signal loginRequest(string username, string password)
    signal userSelected()

    MeoGreeterTheme {
        id: meoTheme
    }

    onHeightChanged: {
        visibleBoundary = mapFromItem(passwordBox, 0, 0).y + passwordBox.height + Kirigami.Units.smallSpacing;
    }

    onUserSelected: {
        passwordBox.clear();
        focusFirstVisibleFormControl();
    }

    QQC2.StackView.onActivating: {
        Qt.callLater(focusFirstVisibleFormControl);
    }

    function focusFirstVisibleFormControl() {
        const nextControl = (userNameInput.visible && !userNameInput.text
            ? userNameInput
            : (passwordBox.visible
                ? passwordBox
                : passwordlessLoginButton));
        nextControl.forceActiveFocus(Qt.TabFocusReason);
    }

    function isRateLimitMessage(message) {
        if (!message)
            return false;
        const lower = String(message).toLowerCase();
        return lower.indexOf("locked") >= 0
                || lower.indexOf("faillock") >= 0
                || lower.indexOf("too many") >= 0
                || lower.indexOf("minutes left") >= 0
                || lower.indexOf("temporarily") >= 0
                || lower.indexOf("锁定") >= 0
                || lower.indexOf("限制") >= 0;
    }

    onNotificationMessageChanged: {
        if (isRateLimitMessage(notificationMessage)) {
            root.rateLimited = true;
        }
    }

    function triggerFailure() {
        root.authenticationFailed = true;
        root.failedAttempts += 1;
        if (root.failedAttempts >= 3 || isRateLimitMessage(root.notificationMessage)) {
            root.rateLimited = true;
        }
        failureShake.restart();
    }

    function startLogin() {
        const username = showUsernamePrompt ? userNameInput.text : userListView.selectedUser;
        const password = passwordBox.text;

        root.authenticationFailed = false;
        if (passwordBox.visible) {
            passwordBox.submitButton.forceActiveFocus();
        } else {
            passwordlessLoginButton.forceActiveFocus();
        }
        loginRequest(username, password);
    }

    SequentialAnimation {
        id: failureShake
        NumberAnimation { target: cardTranslate; property: "x"; to: -10; duration: 55; easing.type: Easing.OutQuad }
        NumberAnimation { target: cardTranslate; property: "x"; to: 10; duration: 75; easing.type: Easing.InOutQuad }
        NumberAnimation { target: cardTranslate; property: "x"; to: -6; duration: 65; easing.type: Easing.InOutQuad }
        NumberAnimation { target: cardTranslate; property: "x"; to: 4; duration: 55; easing.type: Easing.InOutQuad }
        NumberAnimation { target: cardTranslate; property: "x"; to: 0; duration: 50; easing.type: Easing.OutQuad }
    }

    ColumnLayout {
        id: contentColumn
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 520)
        spacing: 18

        transform: Translate {
            id: cardTranslate
            x: 0
        }

        // System-unified MeoUI ClamShell avatar carousel
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 168
            visible: root.showUserList && userListView.count > 0

            ListView {
                id: userListView
                anchors.centerIn: parent
                width: Math.min(parent.width, count > 1 ? 440 : 280)
                height: parent.height
                orientation: ListView.Horizontal
                clip: true
                interactive: count > 1
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: (width - delegateWidth) / 2
                preferredHighlightEnd: (width + delegateWidth) / 2
                highlightMoveDuration: meoTheme.durationSpatial

                readonly property real delegateWidth: count > 1 ? 156 : 260
                readonly property string selectedUser: currentItem ? currentItem.userName : ""

                Behavior on opacity {
                    NumberAnimation {
                        duration: meoTheme.durationFast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: meoTheme.easingStandard
                    }
                }

                delegate: Item {
                    id: userDelegate
                    required property int index
                    required property var model

                    readonly property bool isCurrent: ListView.isCurrentItem
                    readonly property string userName: model.name !== undefined ? model.name : ""
                    readonly property string displayName: model.realName || userName
                    readonly property string avatarPath: model.icon !== undefined ? model.icon : ""
                    readonly property bool needsPassword: model.needsPassword !== undefined ? model.needsPassword : true
                    readonly property real avatarSize: isCurrent ? 116 : 82

                    width: userListView.delegateWidth
                    height: userListView.height
                    opacity: isCurrent ? 1.0 : 0.62

                    Behavior on opacity {
                        NumberAnimation {
                            duration: meoTheme.durationDefault
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: meoTheme.easingStandard
                        }
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 10

                        MeoGreeterAvatar {
                            anchors.horizontalCenter: parent.horizontalCenter
                            size: userDelegate.avatarSize
                            source: userDelegate.avatarPath
                            displayName: userDelegate.displayName
                            selected: userDelegate.isCurrent

                            Behavior on size {
                                NumberAnimation {
                                    duration: meoTheme.durationSpatial
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: meoTheme.easingEmphasizedDecelerate
                                }
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: userDelegate.width - 8
                            text: userDelegate.displayName
                            font.family: meoTheme.plainFont
                            font.pixelSize: userDelegate.isCurrent ? 20 : 14
                            font.weight: userDelegate.isCurrent ? Font.DemiBold : Font.Normal
                            color: "white"
                            style: Text.Outline
                            styleColor: Qt.rgba(0, 0, 0, 0.35)
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            maximumLineCount: 2
                            wrapMode: Text.WordWrap
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: userListView.count > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            userListView.currentIndex = userDelegate.index;
                            root.userSelected();
                        }
                    }
                }
            }
        }

        // Unified ClamShell avatar for "Other..." manual username prompt
        MeoGreeterAvatar {
            Layout.alignment: Qt.AlignHCenter
            visible: root.showUsernamePrompt || userListView.count === 0
            size: 104
            source: ""
            displayName: userNameInput.text
            selected: true
        }

        // Graphical lockout / rate-limit feedback banner
        Rectangle {
            id: lockoutBanner
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            Layout.maximumWidth: 420
            visible: root.rateLimited
            implicitHeight: lockoutBannerRow.implicitHeight + 24
            radius: 20
            color: Qt.alpha(meoTheme.errorContainer, 0.96)
            border.width: 1
            border.color: Qt.alpha(meoTheme.error, 0.65)

            RowLayout {
                id: lockoutBannerRow
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Rectangle {
                    Layout.alignment: Qt.AlignVCenter
                    width: 36
                    height: 36
                    radius: 18
                    color: Qt.alpha(meoTheme.error, 0.16)

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        source: "object-locked"
                        isMask: true
                        color: meoTheme.onErrorContainer
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        text: i18nd("plasma_login", "Too many failed attempts — account temporarily locked")
                        font.family: meoTheme.plainFont
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: meoTheme.onErrorContainer
                        wrapMode: Text.WordWrap
                    }

                    Text {
                        Layout.fillWidth: true
                        text: root.notificationMessage !== ""
                              ? root.notificationMessage
                              : i18nd("plasma_login", "Authentication is temporarily restricted by system policy (faillock). Wait a few minutes before retrying.")
                        font.family: meoTheme.plainFont
                        font.pixelSize: 12
                        color: meoTheme.onErrorContainer
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        // Status / Error pill
        Rectangle {
            id: notificationPill
            Layout.alignment: Qt.AlignHCenter
            visible: !root.rateLimited && root.notificationMessage !== ""
            implicitWidth: Math.min(contentColumn.width, notificationLabel.implicitWidth + 28)
            implicitHeight: notificationLabel.implicitHeight + 14
            radius: height / 2
            color: root.authenticationFailed
                   ? Qt.alpha(meoTheme.errorContainer, 0.94)
                   : Qt.alpha(meoTheme.surfaceContainerHigh, 0.92)
            border.width: 1
            border.color: root.authenticationFailed
                          ? Qt.alpha(meoTheme.error, 0.55)
                          : Qt.alpha(meoTheme.outlineVariant, 0.5)

            Text {
                id: notificationLabel
                anchors.centerIn: parent
                width: Math.min(implicitWidth, contentColumn.width - 28)
                text: root.notificationMessage
                font.family: meoTheme.plainFont
                font.pixelSize: 13
                font.weight: Font.Medium
                color: root.authenticationFailed ? meoTheme.onErrorContainer : meoTheme.onSurface
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }

        // Username field for "Other..." prompt
        QQC2.TextField {
            id: userNameInput
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 308
            Layout.preferredHeight: 52
            leftPadding: 48
            rightPadding: 20
            verticalAlignment: TextInput.AlignVCenter
            font.family: meoTheme.plainFont
            font.pixelSize: 15
            color: meoTheme.onSurface
            placeholderTextColor: meoTheme.onSurfaceVariant
            text: ""
            visible: root.showUsernamePrompt
            focus: root.showUsernamePrompt
            placeholderText: i18nd("plasma_login", "Username")

            background: Rectangle {
                radius: height / 2
                color: Qt.alpha(meoTheme.surfaceContainer, 0.90)
                border.width: userNameInput.activeFocus ? 2 : 1
                border.color: userNameInput.activeFocus ? meoTheme.primary : Qt.alpha(meoTheme.outlineVariant, 0.65)
            }

            Kirigami.Icon {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                source: "user-identity"
                isMask: true
                color: meoTheme.onSurfaceVariant
            }

            onAccepted: {
                if (root.loginScreenUiVisible) {
                    passwordBox.forceActiveFocus();
                }
            }
        }

        // Meo M3 Pill Password Field
        MeoGreeterPasswordField {
            id: passwordBox
            Layout.alignment: Qt.AlignHCenter
            placeholderText: i18nd("plasma_login", "Password")
            focus: !root.showUsernamePrompt
            failed: root.authenticationFailed
            visible: root.showUsernamePrompt
                     || (userListView.currentItem ? userListView.currentItem.needsPassword : true)

            onUnlockRequested: {
                if (root.loginScreenUiVisible) {
                    root.startLogin();
                }
            }

            onTextChanged: {
                if (text.length > 0 && root.authenticationFailed) {
                    root.authenticationFailed = false;
                }
            }

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Left && !text) {
                    userListView.decrementCurrentIndex();
                    event.accepted = true;
                }
                if (event.key === Qt.Key_Right && !text) {
                    userListView.incrementCurrentIndex();
                    event.accepted = true;
                }
            }

            Connections {
                target: PlasmaLogin.Authenticator

                function onLoginFailed() {
                    passwordBox.selectAll();
                    passwordBox.forceActiveFocus();
                    root.triggerFailure();
                }
            }
        }

        // Passwordless sign-in pill button
        QQC2.AbstractButton {
            id: passwordlessLoginButton
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.max(160, passwordlessLabel.implicitWidth + 48)
            Layout.preferredHeight: 52
            visible: !passwordBox.visible
            hoverEnabled: true
            focusPolicy: Qt.TabFocus
            Accessible.name: i18nd("plasma_login", "Log In")
            onClicked: root.startLogin()
            Keys.onEnterPressed: clicked()
            Keys.onReturnPressed: clicked()

            background: Rectangle {
                radius: height / 2
                color: passwordlessLoginButton.pressed
                       ? Qt.darker(meoTheme.primary, 1.12)
                       : meoTheme.primary
                scale: passwordlessLoginButton.pressed ? 0.96 : 1.0
            }

            contentItem: Text {
                id: passwordlessLabel
                text: i18nd("plasma_login", "Log In")
                font.family: meoTheme.plainFont
                font.pixelSize: 15
                font.weight: Font.Medium
                color: meoTheme.onPrimary
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Subtle secondary actions (e.g. Other... / List Users)
        Flow {
            id: actionItemsLayout
            Layout.alignment: Qt.AlignHCenter
            Layout.maximumWidth: contentColumn.width
            Layout.topMargin: 2
            spacing: 10
        }
    }

    // Synchronise state with PlasmaLogin.GreeterState
    Item {
        id: sync

        readonly property bool isUserList: root.showUserList && !root.showUsernamePrompt

        Component.onCompleted: {
            if (sync.isUserList) {
                userListView.currentIndex = PlasmaLogin.GreeterState.userListIndex;
                passwordBox.text = PlasmaLogin.GreeterState.userListPassword;
            } else {
                userNameInput.text = PlasmaLogin.StateConfig.lastLoggedInUser;
                passwordBox.text = PlasmaLogin.GreeterState.userPromptPassword;
                focusFirstVisibleFormControl();
            }

            passwordBox.showPassword = PlasmaLogin.GreeterState.showPassword;
        }

        Connections {
            target: userListView

            function onCurrentIndexChanged() {
                if (!sync.isUserList) {
                    return;
                }
                if (PlasmaLogin.GreeterState.userListIndex !== userListView.currentIndex) {
                    PlasmaLogin.GreeterState.userListIndex = userListView.currentIndex;
                }
            }
        }

        Connections {
            target: userNameInput

            function onTextChanged() {
                if (!sync.isUserList) {
                    if (PlasmaLogin.GreeterState.userPromptUsername !== userNameInput.text) {
                        PlasmaLogin.GreeterState.userPromptUsername = userNameInput.text;
                    }
                }
            }
        }

        Connections {
            target: passwordBox

            function onTextChanged() {
                if (sync.isUserList) {
                    if (PlasmaLogin.GreeterState.userListPassword !== passwordBox.text) {
                        PlasmaLogin.GreeterState.userListPassword = passwordBox.text;
                    }
                } else {
                    if (PlasmaLogin.GreeterState.userPromptPassword !== passwordBox.text) {
                        PlasmaLogin.GreeterState.userPromptPassword = passwordBox.text;
                    }
                }
            }

            function onShowPasswordChanged() {
                if (PlasmaLogin.GreeterState.showPassword !== passwordBox.showPassword) {
                    PlasmaLogin.GreeterState.showPassword = passwordBox.showPassword;
                }
            }
        }

        Connections {
            target: PlasmaLogin.GreeterState

            function onUserListIndexChanged() {
                if (!sync.isUserList) {
                    return;
                }
                if (userListView.currentIndex !== PlasmaLogin.GreeterState.userListIndex) {
                    userListView.currentIndex = PlasmaLogin.GreeterState.userListIndex;
                }
            }

            function onUserListPasswordChanged() {
                if (!sync.isUserList) {
                    return;
                }
                if (passwordBox.text !== PlasmaLogin.GreeterState.userListPassword) {
                    passwordBox.text = PlasmaLogin.GreeterState.userListPassword;
                }
            }

            function onUserPromptUsernameChanged() {
                if (sync.isUserList) {
                    return;
                }
                if (userNameInput.text !== PlasmaLogin.GreeterState.userPromptUsername) {
                    userNameInput.text = PlasmaLogin.GreeterState.userPromptUsername;
                }
            }

            function onUserPromptPasswordChanged() {
                if (sync.isUserList) {
                    return;
                }
                if (passwordBox.text !== PlasmaLogin.GreeterState.userPromptPassword) {
                    passwordBox.text = PlasmaLogin.GreeterState.userPromptPassword;
                }
            }

            function onShowPasswordChanged() {
                if (passwordBox.showPassword !== PlasmaLogin.GreeterState.showPassword) {
                    passwordBox.showPassword = PlasmaLogin.GreeterState.showPassword;
                }
            }
        }
    }
}
