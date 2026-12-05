import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: root
    property string iconFontFamily: "Icons"
    property string doorIconGlyph: "\ue912"

    // 0: First launch (only one session and first time logging in)
    // 1: First login for a new session while other sessions exist
    // 2: Re-login
    property int launchType: 0

    signal loginClicked(string instanceUrl, string email, string password)
    signal registerClicked()
    signal switchUserClicked(int localId)
    property alias inactiveUsers: usersView.model

    Column {
        anchors.centerIn: parent
        spacing: 4

        Text {
            font.family: root.iconFontFamily
            text: doorIconGlyph
            font.pixelSize: 120
            color: Theme.primaryColor
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 16
        }

        Text {
            text: qsTr("Hello.")
            font.pixelSize: 20
            font.bold: true

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 8
        }

        AnemoneoOutlinedInput {
            id: instanceUrlInput
            placeholderText: qsTr("https://your-server.com")
            inputMethodHints: Qt.ImhUrlCharactersOnly
            width: 300
            height: 50
            anchors.bottomMargin: 4
            visible: root.launchType === 0 || root.launchType === 1
        }

        AnemoneoOutlinedInput {
            id: emailInput
            placeholderText: qsTr("Email")
            inputMethodHints: Qt.ImhEmailCharactersOnly
            width: 300
            height: 50
            anchors.bottomMargin: 4
        }

        AnemoneoOutlinedInput {
            id: passwordInput
            placeholderText: qsTr("Password")
            echoMode: TextInput.Password
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhHiddenText
            width: 300
            height: 50
            anchors.bottomMargin: 4
        }

        AnemoneoSolidButton {
            id: loginButton
            text: qsTr("Sign In")
            width: 300
            height: 50
            anchors.bottomMargin: 4

            onClicked: {
                root.loginClicked(instanceUrlInput.text, emailInput.text, passwordInput.text)
            }
        }

        AnemoneoOutlinedButton {
            id: registerButton
            text: qsTr("Sign Up")
            width: 300
            height: 50
            anchors.bottomMargin: 4

            onClicked: {
                root.registerClicked()
            }
        }
    }

    AnemoneoTextButton {
        id: switchUserButton
        text: qsTr("Switch User")
        x: 8
        y: 8

        onClicked: {
            if(usersMenu.visible) {
                usersMenu.close()
            }
            else {
                usersMenu.popup(switchUserButton, 20, switchUserButton.height + 4)
            }
        }
    }

    AnemoneoMenu {
        id: usersMenu

        Repeater {
            id: usersView

            delegate: AnemoneoMenuItem {
                required property int localId
                required property string name
                required property string email

                text: name
                onTriggered: {
                    root.switchUserClicked(localId)
                }
            }
        }
    }
}
