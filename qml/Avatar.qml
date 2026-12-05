import QtQuick

Item {
    id: root

    property var user: null
    property real radius: width / 2

    readonly property string avatarUrl: user.avatarUrl

    readonly property string initial: user.name.trim().charAt(0)

    readonly property color randomColor: Qt.hsla(
        Math.random(),
        0.55,
        0.55,
        1.0
    )

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: randomColor
        visible: !avatarImage.visible

        Text {
            anchors.centerIn: parent
            text: root.initial
            color: "white"
            font.pixelSize: root.width * 0.45
            font.weight: Font.DemiBold
        }
    }

    Image {
        id: avatarImage

        anchors.fill: parent
        source: root.avatarUrl
        visible: status === Image.Ready

        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true

        layer.enabled: true
        layer.effect: null

        Rectangle {
            anchors.fill: parent
            radius: root.radius
            color: "transparent"
            border.width: 0
        }
    }

    clip: true
}
