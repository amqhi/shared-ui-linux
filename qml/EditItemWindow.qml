import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 360
    height: 180
    modality: Qt.ApplicationModal
    color: Theme.backgroundColor

    // null creates a folder. An id updates that item.
    property var itemId: null
    property var itemAttributes: ({})
    property int itemType: 0

    signal confirmed(var itemId, int itemType, var attributes)

    function open(attributes) {
        itemAttributes = attributes || {}
        nameField.text = itemAttributes.name || ""
        nameField.errorText = ""
        show()
        nameField.forceActiveFocus()
    }

    function submit() {
        const name = nameField.text.trim()
        if (name.length === 0) {
            nameField.errorText = qsTr("Enter a name")
            nameField.forceActiveFocus()
            return
        }

        const attributes = {
            name: name,
            parentId: itemAttributes.parentId,
            encrypted: !!itemAttributes.encrypted
        }
        if (itemAttributes.comment)
            attributes.comment = itemAttributes.comment
        if (itemAttributes.eventAt !== undefined && itemAttributes.eventAt !== null)
            attributes.eventAt = itemAttributes.eventAt
        if (itemAttributes.appScope !== undefined && itemAttributes.appScope !== null)
            attributes.appScope = itemAttributes.appScope

        confirmed(itemId, itemType, attributes)
        close()
    }

    // TODO: inputs for remaining fields for item

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        AnemoneoOutlinedInput {
            id: nameField
            Layout.fillWidth: true
            placeholderText: qsTr("Name")
            onAccepted: root.submit()
            onTextChanged: {
                if (errorText.length > 0 && text.trim().length > 0)
                    errorText = ""
            }
        }

        Item {
            Layout.fillHeight: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Item {
                Layout.fillWidth: true
            }

            AnemoneoTextButton {
                text: qsTr("Cancel")
                onClicked: root.close()
            }

            AnemoneoSolidButton {
                text: qsTr("Save")
                onClicked: root.submit()
            }
        }
    }
}
