import QtQuick

SplitView {
    id: root

    property alias sidebar: sidebarContent.data
    property alias content: mainContent.data

    orientation: Qt.Horizontal

    Item {
        SplitView.preferredWidth: 240
        SplitView.minimumWidth: 160
        SplitView.maximumWidth: 400

        Item {
            id: sidebarContent
            anchors.fill: parent
        }
    }

    Item {
        SplitView.fillWidth: true

        Item {
            id: mainContent
            anchors.fill: parent
        }
    }
}