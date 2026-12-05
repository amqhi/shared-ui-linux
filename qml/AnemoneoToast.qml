import QtQuick
import QtQuick.Controls

Item {
    id: root

    property string message: ""
    property int duration: 2500
    visible: false

    implicitWidth: toastBackground.implicitWidth
    implicitHeight: toastBackground.implicitHeight

    opacity: visible ? 1.0 : 0.0
    scale: visible ? 1.0 : 0.96

    Rectangle {
        id: toastBackground

        anchors.fill: parent

        implicitWidth: toastText.implicitWidth + 32
        implicitHeight: toastText.implicitHeight + 24

        radius: 10
        color: "#303030"

        Text {
            id: toastText

            anchors.centerIn: parent

            text: root.message
            color: "white"
            font.pixelSize: 14
        }
    }

    Behavior on opacity {
        NumberAnimation { duration: 160 }
    }

    Behavior on scale {
        NumberAnimation { duration: 160 }
    }

    Timer {
        id: hideTimer

        interval: root.duration
        onTriggered: root.visible = false
    }

    function show(text, timeout = 2500) {
        message = text
        duration = timeout
        visible = true

        hideTimer.restart()
    }

    function dismiss() {
        hideTimer.stop()
        visible = false
    }
}