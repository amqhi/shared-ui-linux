import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: root
    property string iconFontFamily: "Icons"
    property string doorIconGlyph: "\ue912"

    signal registerClicked(string instanceUrl, string name, string email, string password)
    signal loginClicked()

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
            text: qsTr("Welcome.")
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
            visible: showInstanceUrlInput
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
            id: nameInput
            placeholderText: qsTr("Name")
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

        AnemoneoOutlinedInput {
            id: passwordConfirmInput
            placeholderText: qsTr("Confirm Password")
            echoMode: TextInput.Password
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhHiddenText
            width: 300
            height: 50
            anchors.bottomMargin: 4
        }

        AnemoneoSolidButton {
            id: registerButton
            text: qsTr("Sign Up")
            width: 300
            height: 50
            anchors.bottomMargin: 4

            onClicked: {
                // TODO: check if inputs values valid
                root.registerClicked(instanceUrlInput.text, nameInput.text, emailInput.text, passwordInput.text)
            }
        }

        AnemoneoOutlinedButton {
            id: loginButton
            text: qsTr("Sign In")
            width: 300
            height: 50
            anchors.bottomMargin: 4

            onClicked: {
                root.loginClicked()
            }
        }
    }
}
