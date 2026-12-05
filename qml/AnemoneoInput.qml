import QtQuick

// Filled text field. A line along the bottom shows focus and error.
Item {
    id: root

    implicitWidth: 240
    implicitHeight: column.implicitHeight

    property alias text: field.text
    property alias placeholderText: placeholder.text
    property alias label: labelText.text
    property alias echoMode: field.echoMode
    property alias readOnly: field.readOnly
    property alias maximumLength: field.maximumLength
    property alias inputMethodHints: field.inputMethodHints
    property alias validator: field.validator
    property string errorText: ""
    property bool error: false

    readonly property bool showError: error || errorText.length > 0

    signal accepted()

    activeFocusOnTab: false
    opacity: enabled ? 1 : 0.45

    function clear() {
        field.clear()
    }

    function forceActiveFocus() {
        field.forceActiveFocus()
    }

    Column {
        id: column
        width: root.width
        spacing: 4

        Text {
            id: labelText
            width: parent.width
            visible: text.length > 0
            font.pixelSize: 12
            elide: Text.ElideRight
            color: root.showError ? Theme.errorColor
                 : field.activeFocus ? Theme.primaryColor
                 : Theme.textColorSecondary
        }

        Rectangle {
            id: box
            width: parent.width
            height: 40
            radius: 8
            color: Theme.surfaceColor
            clip: true

            HoverHandler {
                id: hover
                cursorShape: Qt.IBeamCursor
            }

            MouseArea {
                anchors.fill: parent
                onPressed: field.forceActiveFocus()
            }

            Text {
                id: placeholder
                anchors.fill: field
                visible: field.text.length === 0 && field.preeditText.length === 0
                color: Theme.textColorHint
                font: field.font
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            TextInput {
                id: field
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                selectByMouse: true
                activeFocusOnTab: true
                color: Theme.textColorPrimary
                selectionColor: Qt.alpha(Theme.primaryColor, 0.28)
                selectedTextColor: Theme.textColorPrimary
                font.pixelSize: 14
                passwordCharacter: "•"
                Accessible.name: labelText.text.length > 0 ? labelText.text : placeholder.text
                onAccepted: root.accepted()
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: field.activeFocus || root.showError ? 2 : 1
                color: root.showError ? Theme.errorColor
                     : field.activeFocus ? Theme.primaryColor
                     : hover.hovered ? Theme.textColorSecondary
                     : Theme.dividerColor
            }
        }

        Text {
            width: parent.width
            visible: root.errorText.length > 0
            text: root.errorText
            color: Theme.errorColor
            font.pixelSize: 12
            wrapMode: Text.Wrap
        }
    }
}
