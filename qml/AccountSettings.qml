import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// TODO: decorate AccountSettings component
Column {
    id: root
    property var user

    signal logoutClicked()
    signal changePasswordClicked()
    signal changeUsernameClicked()
    signal changeBirthdateClicked()
    signal changeEmailClicked()
    signal changeProfilePictureClicked()

    RowLayout {
        spacing: 8

        Avatar {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            Layout.leftMargin: 8
            Layout.alignment: Qt.AlignVCenter
            user: root.user
        }

        Column {
            Layout.fillWidth: true
            Layout.rightMargin: 8
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            Text {
                text: root.user.name
                color: Theme.textColorPrimary
            }

            Text {
                text: root.user.email
                color: Theme.textColorSecondary
            }
        }

    }

    // Button {
    //     text: qsTr("Change Password")
    //     onClicked: root.changePasswordClicked()
    // }
    //
    // Button {
    //     text: qsTr("Change Username")
    //     onClicked: root.changeUsernameClicked()
    // }
    //
    // Button {
    //     text: qsTr("Change Birthdate")
    //     onClicked: root.changeBirthdateClicked()
    // }
    //
    // Button {
    //     text: qsTr("Change Email")
    //     onClicked: root.changeEmailClicked()
    // }
    //
    // Button {
    //     text: qsTr("Change Profile Picture")
    //     onClicked: root.changeProfilePictureClicked()
    // }

    Button {
        text: qsTr("Sign Out")
        onClicked: root.logoutClicked()
    }
}
