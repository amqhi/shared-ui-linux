import QtQuick
import QtQuick.Layouts

// Text button. The label uses primaryColor, with no fill or border at rest.
// width and height set on the instance are kept, including inside a Layout.
Item {
    id: root

    implicitWidth: Math.max(64, label.implicitWidth + 24)
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    Component.onCompleted: {
        if (Math.abs(width - implicitWidth) > 0.5)
            Layout.preferredWidth = width
        else
            Layout.preferredWidth = Qt.binding(() => root.implicitWidth)

        if (Math.abs(height - implicitHeight) > 0.5)
            Layout.preferredHeight = height
        else
            Layout.preferredHeight = Qt.binding(() => root.implicitHeight)
    }

    property string text: ""

    signal clicked()

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: root.clicked()
    opacity: enabled ? 1 : 0.45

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
        radius: 8
        color: tap.pressed ? Qt.alpha(Theme.primaryColor, 0.16)
             : hover.hovered ? Qt.alpha(Theme.primaryColor, 0.08)
             : "transparent"
        border.width: root.activeFocus ? 1 : 0
        border.color: Theme.primaryColor
    }

    Text {
        id: label
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        font.pixelSize: 14
        font.weight: Font.Medium
        color: Theme.primaryColor
        text: root.text
    }
}
