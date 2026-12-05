import QtQuick

Item {
    id: root

    implicitWidth: 32
    implicitHeight: 32
    width: 32
    height: 32

    property string icon: ""
    property string iconFontFamily: "Icons"
    property color color: Theme.iconButtonColor
    property string accessibleName: ""
    property int iconSize: 22

    signal clicked()

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: accessibleName
    Accessible.onPressAction: root.clicked()

    HoverHandler {
        id: hover
        cursorShape: Qt.ArrowCursor
    }

    TapHandler {
        id: tap
        onTapped: root.clicked()
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.clicked()
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: tap.pressed ? Qt.alpha(root.color, 0.16)
             : hover.hovered ? Qt.alpha(root.color, 0.08)
             : "transparent"
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 6
        color: "transparent"
        border.width: root.activeFocus ? 1 : 0
        border.color: Qt.alpha(root.color, 0.45)
    }

    Text {
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: root.iconFontFamily
        font.pixelSize: iconSize
        color: root.color
        text: root.icon
    }
}
