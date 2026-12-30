import QtQuick
import QtQuick.Controls.Basic

// Icon button that opens an AnemoneoMenu. Child AnemoneoMenuItems are placed in the menu.
// The chevron is shown only when chevronIcon is set.
Item {
    id: root

    implicitWidth: chevronIcon === "" ? 32 : content.implicitWidth + 12
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property string icon: ""
    property string chevronIcon: ""
    property string iconFontFamily: "Icons"
    property color color: Theme.iconButtonColor
    property string accessibleName: ""
    property int iconSize: 22
    property int chevronSize: 14
    property int menuAlignment: Qt.AlignLeft
    property int menuSpacing: 4

    default property alias menuContent: menu.contentData
    readonly property alias menu: menu
    readonly property bool menuOpen: menu.visible

    function openMenu() {
        const x = root.menuAlignment === Qt.AlignRight ? root.width - menu.width : 0
        menu.popup(root, x, root.height + root.menuSpacing)
    }

    function toggleMenu() {
        if (menu.visible)
            menu.close()
        else
            openMenu()
    }

    activeFocusOnTab: true
    Accessible.role: Accessible.ButtonMenu
    Accessible.name: accessibleName
    Accessible.onPressAction: root.toggleMenu()
    opacity: enabled ? 1 : 0.45

    HoverHandler {
        id: hover
        cursorShape: Qt.ArrowCursor
    }

    TapHandler {
        id: tap
        onTapped: root.toggleMenu()
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter
                || event.key === Qt.Key_Down) {
            root.toggleMenu()
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: tap.pressed || menu.visible ? Qt.alpha(root.color, 0.16)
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

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 2

        Text {
            anchors.verticalCenter: parent.verticalCenter
            font.family: root.iconFontFamily
            font.pixelSize: root.iconSize
            color: root.color
            text: root.icon
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.chevronIcon !== ""
            font.family: root.iconFontFamily
            font.pixelSize: root.chevronSize
            color: root.color
            text: root.chevronIcon
        }
    }

    // Closing on any outside press would close the menu on the button press,
    // and the following tap would reopen it.
    AnemoneoMenu {
        id: menu
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
    }
}
