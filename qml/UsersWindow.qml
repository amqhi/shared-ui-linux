import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 340
    height: 500
    title: qsTr("Users")
    color: Theme.backgroundColor

    property var activeUser
    property alias inactiveUsers: usersView.model
    signal addUserClicked()
    signal userClicked(int localId)

    ScrollView {
        anchors.fill: parent
        contentWidth: availableWidth

        ColumnLayout {

            width: parent.width
            spacing: 0
            Layout.alignment: Qt.AlignHCenter

            Avatar {
                width: 100
                height: 100

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 16
                Layout.bottomMargin: 8

                user: activeUser
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 16

                text: activeUser.name
                color: Theme.titleColor
                font.pixelSize: 20
                font.bold: Theme.titleBold
            }

            Repeater {
                id: usersView

                delegate: Rectangle {
                    id: listItem
                    width: 300
                    height: 50
                    color: Theme.surfaceColor

                    Layout.alignment: Qt.AlignHCenter
                    required property int localId
                    required property string name
                    required property string email
                    required property string avatarUrl
                    required property int index

                    bottomLeftRadius: 0
                    bottomRightRadius: 0
                    topLeftRadius: index === 0 ? 8 : 0
                    topRightRadius: index === 0 ? 8 : 0

                    RowLayout {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Avatar {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 40
                            Layout.leftMargin: 8
                            Layout.alignment: Qt.AlignVCenter
                            user: ({
                                name: listItem.name,
                                avatarUrl: listItem.avatarUrl
                            })
                        }

                        Column {
                            Layout.fillWidth: true
                            Layout.rightMargin: 8
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 0

                            Text {
                                text: listItem.name
                                color: Theme.textColorPrimary
                            }

                            Text {
                                text: listItem.email
                                color: Theme.textColorSecondary
                            }
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        topLeftRadius: listItem.topLeftRadius
                        topRightRadius: listItem.topRightRadius
                        bottomLeftRadius: listItem.bottomLeftRadius
                        bottomRightRadius: listItem.bottomRightRadius
                        color: userTap.pressed ? Qt.alpha(Theme.textColorPrimary, 0.16)
                             : userHover.hovered ? Qt.alpha(Theme.textColorPrimary, 0.08)
                             : "transparent"

                        HoverHandler {
                            id: userHover
                            cursorShape: Qt.ArrowCursor
                        }

                        TapHandler {
                            id: userTap
                            onTapped: userClicked(listItem.localId)
                        }
                    }

                    // divider
                    Rectangle {
                        width: parent.width - 16
                        height: 1
                        color: Theme.dividerColor
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                    }
                }
            }

            Rectangle {
                width: 300
                height: 50
                Layout.alignment: Qt.AlignHCenter
                color: Theme.surfaceColor
                bottomLeftRadius: 8
                bottomRightRadius: 8
                topLeftRadius: usersView.count > 0 ? 0 : 8
                topRightRadius: usersView.count > 0 ? 0 : 8

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Add User")
                    color: Theme.textColorPrimary
                }

                Rectangle {
                    anchors.fill: parent
                    topLeftRadius: parent.topLeftRadius
                    topRightRadius: parent.topRightRadius
                    bottomLeftRadius: parent.bottomLeftRadius
                    bottomRightRadius: parent.bottomRightRadius
                    color: addTap.pressed ? Qt.alpha(Theme.textColorPrimary, 0.16)
                         : addHover.hovered ? Qt.alpha(Theme.textColorPrimary, 0.08)
                         : "transparent"

                    HoverHandler {
                        id: addHover
                        cursorShape: Qt.ArrowCursor
                    }

                    TapHandler {
                        id: addTap
                        onTapped: addUserClicked()
                    }
                }
            }

        }
    }
}