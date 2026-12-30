import QtQuick

// Segmented tab switcher. Tabs share the width of the widest one, and the
// selection pill slides to the current tab. Page switching is left to the
// caller, e.g. bind a StackLayout's currentIndex to this currentIndex.
//
// model: array of { title: string, icon: string }. icon is an optional glyph
// from iconFontFamily; tabs without one show only the title.
Item {
    id: root

    property var model: []
    property int currentIndex: 0
    property string iconFontFamily: "Icons"
    property int iconSize: 16
    property int spacing: 4

    readonly property int count: repeater.count

    // Emitted only for user-initiated changes, after currentIndex is updated.
    signal activated(int index)

    property real _tabWidth: 0
    property bool _animate: false

    implicitWidth: count > 0 ? count * _tabWidth + (count - 1) * spacing : 0
    implicitHeight: 34

    activeFocusOnTab: true
    Accessible.role: Accessible.PageTabList

    Component.onCompleted: Qt.callLater(() => root._animate = true)

    function _updateTabWidth() {
        let w = 0
        for (let i = 0; i < repeater.count; ++i) {
            const item = repeater.itemAt(i)
            if (item)
                w = Math.max(w, item.contentWidth)
        }
        _tabWidth = w
    }

    function _select(index) {
        if (index < 0 || index >= count || index === currentIndex)
            return
        currentIndex = index
        activated(index)
    }

    Keys.onPressed: (event) => {
        const forward = LayoutMirroring.enabled ? Qt.Key_Left : Qt.Key_Right
        const backward = LayoutMirroring.enabled ? Qt.Key_Right : Qt.Key_Left
        if (event.key === forward) {
            _select(Math.min(currentIndex + 1, count - 1))
            event.accepted = true
        } else if (event.key === backward) {
            _select(Math.max(currentIndex - 1, 0))
            event.accepted = true
        } else if (event.key === Qt.Key_Home) {
            _select(0)
            event.accepted = true
        } else if (event.key === Qt.Key_End) {
            _select(count - 1)
            event.accepted = true
        }
    }

    Rectangle {
        id: pill
        visible: root.currentIndex >= 0 && root.currentIndex < root.count
        x: root.currentIndex * (root._tabWidth + root.spacing)
        width: root._tabWidth
        height: root.height
        radius: 8
        color: Qt.alpha(Theme.textColorPrimary, 0.10)
        border.width: root.activeFocus ? 1 : 0
        border.color: Theme.primaryColor

        Behavior on x {
            enabled: root._animate
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    Row {
        spacing: root.spacing
        height: root.height

        Repeater {
            id: repeater
            model: root.model

            onItemAdded: root._updateTabWidth()
            onItemRemoved: root._updateTabWidth()

            delegate: Item {
                id: tab

                required property var modelData
                required property int index

                readonly property bool selected: index === root.currentIndex
                readonly property string iconGlyph: modelData.icon ?? ""
                readonly property real contentWidth: content.implicitWidth + 32

                width: root._tabWidth
                height: root.height

                onContentWidthChanged: root._updateTabWidth()

                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.title ?? ""
                Accessible.selected: selected
                Accessible.onPressAction: root._select(index)

                HoverHandler {
                    id: hover
                    cursorShape: Qt.ArrowCursor
                }

                TapHandler {
                    id: tap
                    onTapped: root._select(tab.index)
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: tab.selected ? "transparent"
                         : tap.pressed ? Qt.alpha(Theme.textColorPrimary, 0.10)
                         : hover.hovered ? Qt.alpha(Theme.textColorPrimary, 0.05)
                         : "transparent"
                }

                Row {
                    id: content
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        visible: tab.iconGlyph !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: root.iconFontFamily
                        font.pixelSize: root.iconSize
                        color: Theme.textColorPrimary
                        text: tab.iconGlyph
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: Theme.textColorPrimary
                        text: tab.modelData.title ?? ""
                    }
                }
            }
        }
    }
}
