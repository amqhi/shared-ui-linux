pragma ComponentBehavior: Bound

import QtQuick
import QtQml.Models
import QtQuick.Controls

// Grid of items (folders and files). It knows nothing about the core, only the roles of its model.
//
// Roles the model has to provide:
//   itemId          var     Opaque identifier of the item (a QUuid from the core model; only passed back out)
//   name            string
//   iconType        string  "pdf", "document", "text", "markdown", "file", ... (anything else is "unknown")
//   thumbnailSource url     Empty if the item has no thumbnail
//   folderColor     color   Invalid color means defaultFolderColor. Only used by folders
//   progress        real    0..1 while bytes are moving. Below 0 means no transfer fraction yet.
//
// Selection works like a desktop file manager: click, Ctrl/Cmd+click to toggle, Shift+click for a range,
// and a rubber band with the mouse. The selection is kept by itemId, and the view only reports it through
// selectedItemIds. The selection is cleared when the model is reset or replaced.
// A double click on an item without modifiers emits itemActivated; a single click only selects.
// The model has to be a QAbstractItemModel (the ids are read through a DelegateModel).
//
// A mouse drag on empty space selects with a rubber band. A drag that starts on an item
// moves that item, or the whole selection if it is already selected. Releasing that drag over
// another folder moves the selection into it when canDropOnFolder allows it. The drop is
// cancelled when that folder is one of the dragged items. The view does not open the folder.
// Wheel, trackpad and touch scroll as usual.
//
// The delegate is kept light on purpose because it is what decides the scroll performance. Do not add
// layers, shader effects, Layouts or Loaders to it without measuring.
GridView {
    id: root

    property int minimumCellWidth: 118
    property int iconSize: 86
    property int cellPadding: 8
    property int labelSpacing: 6
    property int labelPixelSize: 12

    property color textColor: Theme.textColorPrimary
    property color defaultFolderColor: Theme.folderIconBackgroundColor
    property color selectionColor: Theme.primaryColor

    // Glyph in front of the name of online-only items, taken from an icon font.
    property string iconFontFamily: "Icons"
    property string onlineOnlyGlyph: "\ue912"


    signal clicked()
    signal secondaryClicked(real x, real y)
    signal itemActivated(var itemId, string itemName, int itemType)
    signal itemSecondaryClicked(var itemId, string itemName, int itemType, real x, real y)
    // The pointer went up while an item drag was active. Drop areas are cleared when Drag.active falls, so the drop has to be taken here.
    signal itemDragReleased(var itemIds)
    // itemDragReleased, for a folder cell that accepted the drag. The folder is not one of itemIds.
    signal folderDropped(var folderId, var itemIds)

    // Return true when this folder may receive the drag. A folder that is part of the drag is rejected first.
    property var canDropOnFolder: null

    // TODO: Dedicated icon for file types that have no icon of their own (apk, zip, ...).
    //       Until then they use the plain file icon.
    property url unknownIconSource: Qt.resolvedUrl("../icons/img_file.png")

    // The itemIds of the selected items, in no particular order.
    property var selectedItemIds: []

    // Distance from the top or bottom edge, and speed (px per 16ms), of scrolling while rubber banding.
    property int autoScrollEdge: 32
    property int autoScrollMaxSpeed: 24

    readonly property int columns: Math.max(1, Math.floor(width / minimumCellWidth))
    readonly property int labelHeight: Math.ceil(labelMetrics.height) * 2

    function clearSelection() {
        if (root.selectedItemIds.length === 0 && root._anchorIndex < 0)
            return
        root._anchorIndex = -1
        root._applySelection({})
    }

    // Selected items as { key: itemId }. It is replaced as a whole on every change so bindings update.
    property var _selected: ({})
    property int _anchorIndex: -1

    // Ids carried by the internal drag started on an item. Sidebar drop areas read them from the drag source.
    property var _dragItemIds: []
    property bool _itemDrag: false
    // Folder cell under the pointer that can take the drag, or null.
    property var _dropFolderId: null

    // Rubber band in content coordinates.
    property real _bandPressX: 0
    property real _bandPressY: 0
    property real _bandX: 0
    property real _bandY: 0
    // Last pointer position in the viewport, for auto scrolling.
    property real _pointerViewportY: 0
    // Selection before the rubber band started. It is kept when Ctrl or Shift is held.
    property var _bandBase: ({})
    property string _bandRange: ""

    function _key(itemId) {
        return String(itemId)
    }

    function _itemAt(index) {
        return itemIdReader.items.get(index).model
    }

    function _itemIdAt(index) {
        return itemIdReader.items.get(index).model.itemId
    }

    function _applySelection(selected) {
        root._selected = selected
        root.selectedItemIds = Object.values(selected)
    }

    // Index of the item whose cell contains the point (content coordinates), or -1.
    function _indexAtPosition(x, y) {
        const column = Math.floor(x / root.cellWidth)
        const row = Math.floor(y / root.cellHeight)
        if (column < 0 || column >= root.columns || row < 0)
            return -1
        const index = row * root.columns + column
        return index < root.count ? index : -1
    }

    function _contentPosition(item, point) {
        return root.contentItem.mapFromItem(item, point)
    }

    function _clamp(value, min, max) {
        return Math.max(min, Math.min(max, value))
    }

    function _handleTap() {
        // The point of the tapped signal has no modifiers, the one of the handler has.
        const point = tapHandler.point
        const position = root._contentPosition(tapHandler.parent, point.position)
        const index = root._indexAtPosition(position.x, position.y)
        const toggle = (point.modifiers & Qt.ControlModifier) !== 0
        const range = (point.modifiers & Qt.ShiftModifier) !== 0

        if (index < 0) {
            // Clicking on empty space clears the selection, unless the user is extending it.
            if (!toggle && !range) {
                root.clearSelection()
                root.clicked()
            }
            return
        }

        const itemId = root._itemIdAt(index)
        const key = root._key(itemId)

        if (range && root._anchorIndex >= 0) {
            const selected = toggle ? Object.assign({}, root._selected) : {}
            const first = Math.min(root._anchorIndex, index)
            const last = Math.max(root._anchorIndex, index)
            for (let i = first; i <= last; ++i) {
                const id = root._itemIdAt(i)
                selected[root._key(id)] = id
            }
            root._applySelection(selected)
        } else if (toggle) {
            const selected = Object.assign({}, root._selected)
            if (key in selected)
                delete selected[key]
            else
                selected[key] = itemId
            root._anchorIndex = index
            root._applySelection(selected)
        } else {
            const selected = {}
            selected[key] = itemId
            root._anchorIndex = index
            root._applySelection(selected)
        }
    }

    function _handleDoubleTap() {
        const point = tapHandler.point
        if ((point.modifiers & (Qt.ControlModifier | Qt.ShiftModifier)) !== 0)
            return
        const position = root._contentPosition(tapHandler.parent, point.position)
        const index = root._indexAtPosition(position.x, position.y)
        if (index < 0)
            return
        const item = root._itemAt(index)
        root.itemActivated(item.itemId, item.name, item.type)
    }

    function _pressIndex(handler) {
        const press = root._contentPosition(handler.parent, handler.centroid.pressPosition)
        return root._indexAtPosition(press.x, press.y)
    }

    function _dragIdsContain(itemId) {
        const key = root._key(itemId)
        for (let i = 0; i < root._dragItemIds.length; ++i) {
            if (root._key(root._dragItemIds[i]) === key)
                return true
        }
        return false
    }

    // Folder cell under the pointer, when the pointer is inside the view. Null over files, gaps, and anything outside.
    function _folderUnderPointer() {
        const local = dragHandler.centroid.position
        if (local.x < 0 || local.y < 0 || local.x > root.width || local.y > root.height)
            return null
        const position = root._contentPosition(dragHandler.parent, local)
        const index = root._indexAtPosition(position.x, position.y)
        if (index < 0)
            return null
        const item = root._itemAt(index)
        return item.type === ItemType.folder ? item : null
    }

    function _acceptsFolderDrop(folderId) {
        if (root._dragIdsContain(folderId))
            return false
        return typeof root.canDropOnFolder === "function" && root.canDropOnFolder(folderId) === true
    }

    function _updateDropFolder() {
        const item = root._folderUnderPointer()
        root._dropFolderId = item && root._acceptsFolderDrop(item.itemId) ? item.itemId : null
    }

    // Dragging a selected item takes the whole selection. Dragging anything else selects that item and takes it alone.
    function _startItemDrag(index) {
        const itemId = root._itemIdAt(index)
        const key = root._key(itemId)
        if (!(key in root._selected)) {
            const selected = {}
            selected[key] = itemId
            root._anchorIndex = index
            root._applySelection(selected)
        }
        root._dragItemIds = root.selectedItemIds.slice()
        root._itemDrag = true
    }

    function _beginBand(handler) {
        const modifiers = handler.centroid.modifiers
        const press = root._contentPosition(handler.parent, handler.centroid.pressPosition)
        root._bandPressX = root._clamp(press.x, 0, root.cellWidth * root.columns)
        root._bandPressY = root._clamp(press.y, 0, root.contentHeight)
        root._bandBase = (modifiers & (Qt.ControlModifier | Qt.ShiftModifier)) ? Object.assign({}, root._selected) : {}
        root._bandRange = ""
        root._anchorIndex = -1
    }

    function _moveBand(handler) {
        root._pointerViewportY = root.mapFromItem(handler.parent, handler.centroid.position).y
        const position = root._contentPosition(handler.parent, handler.centroid.position)
        root._bandX = position.x
        root._bandY = position.y
        root._updateBand()
    }

    // Selects the items whose cells touch the rubber band.
    function _updateBand() {
        const maxX = root.cellWidth * root.columns
        const left = root._clamp(Math.min(root._bandPressX, root._bandX), 0, maxX)
        const right = root._clamp(Math.max(root._bandPressX, root._bandX), 0, maxX)
        const top = root._clamp(Math.min(root._bandPressY, root._bandY), 0, root.contentHeight)
        const bottom = root._clamp(Math.max(root._bandPressY, root._bandY), 0, root.contentHeight)

        const rows = Math.ceil(root.count / root.columns)
        const firstColumn = Math.floor(left / root.cellWidth)
        const lastColumn = Math.min(root.columns - 1, Math.floor(right / root.cellWidth))
        const firstRow = Math.floor(top / root.cellHeight)
        const lastRow = Math.min(rows - 1, Math.floor(bottom / root.cellHeight))

        // Most mouse moves stay inside the same cells.
        const range = firstColumn + "," + lastColumn + "," + firstRow + "," + lastRow
        if (range === root._bandRange)
            return
        root._bandRange = range

        const selected = Object.assign({}, root._bandBase)
        for (let row = firstRow; row <= lastRow; ++row) {
            for (let column = firstColumn; column <= lastColumn; ++column) {
                const index = row * root.columns + column
                if (index >= root.count)
                    break
                const id = root._itemIdAt(index)
                selected[root._key(id)] = id
            }
        }
        root._applySelection(selected)
    }

    clip: true
    reuseItems: true
    cacheBuffer: cellHeight

    cellWidth: Math.floor(width / columns)
    cellHeight: cellPadding + iconSize + labelSpacing + labelHeight + cellPadding
    // Center the columns when the width is not a multiple of the cell width.
    leftMargin: Math.floor((width - cellWidth * columns) / 2)

    onModelChanged: root.clearSelection()

    Connections {
        target: root.model
        ignoreUnknownSignals: true

        function onModelReset() {
            root.clearSelection()
        }
    }

    FontMetrics {
        id: labelMetrics
        font.pixelSize: root.labelPixelSize
    }

    // Reads roles of any row, also of rows that have no delegate right now.
    DelegateModel {
        id: itemIdReader
        model: root.model
        delegate: Item {}
    }

    TapHandler {
        id: tapHandler
        onTapped: root._handleTap()
        onDoubleTapped: root._handleDoubleTap()
    }

    TapHandler {
        id: secondaryTap
        acceptedButtons: Qt.RightButton
        onTapped: {
            const point = secondaryTap.point
            const position = root._contentPosition(secondaryTap.parent, point.position)
            const index = root._indexAtPosition(position.x, position.y)
            if (index < 0) {
                root.secondaryClicked(point.position.x, point.position.y)
                return
            }

            const item = root._itemAt(index)
            const key = root._key(item.itemId)
            if (!(key in root._selected)) {
                const selected = {}
                selected[key] = item.itemId
                root._anchorIndex = index
                root._applySelection(selected)
            }

            root.itemSecondaryClicked(item.itemId, item.name, item.type,
                point.position.x, point.position.y)
        }
    }

    // A drag that starts on an item moves the selection. A drag on empty space rubber-bands.
    // Touch still flicks.
    DragHandler {
        id: dragHandler
        target: null
        acceptedDevices: PointerDevice.Mouse
        acceptedButtons: Qt.LeftButton

        onActiveChanged: {
            if (active) {
                const index = root._pressIndex(dragHandler)
                if (index >= 0) {
                    root._startItemDrag(index)
                    itemDragPayload.followPointer()
                    root._updateDropFolder()
                } else {
                    root._itemDrag = false
                    root._beginBand(dragHandler)
                    root._moveBand(dragHandler)
                }
            } else if (root._itemDrag) {
                const ids = root._dragItemIds
                const local = dragHandler.centroid.position
                const inside = local.x >= 0 && local.y >= 0 && local.x <= root.width && local.y <= root.height
                const folderId = root._dropFolderId
                root._dropFolderId = null
                // A release inside the view is a folder drop or a cancel. Sidebar hover must not also take it.
                if (inside) {
                    if (folderId !== null && root._acceptsFolderDrop(folderId))
                        root.folderDropped(folderId, ids)
                } else {
                    root.itemDragReleased(ids)
                }
                root._itemDrag = false
            }
        }
        onCentroidChanged: {
            if (!active)
                return
            if (root._itemDrag) {
                itemDragPayload.followPointer()
                root._updateDropFolder()
            } else {
                root._moveBand(dragHandler)
            }
        }
    }

    // Follows the pointer above the rest of the window so the sidebar can take the drop.
    Item {
        id: itemDragPayload

        property var itemIds: root._dragItemIds

        width: Math.max(28, dragCount.implicitWidth + 16)
        height: 28
        visible: root._itemDrag
        z: 10000

        Drag.active: root._itemDrag && dragHandler.active
        Drag.keys: ["items"]
        Drag.dragType: Drag.Internal
        Drag.supportedActions: Qt.MoveAction
        Drag.hotSpot.x: width / 2
        Drag.hotSpot.y: height / 2

        function followPointer() {
            const overlay = Overlay.overlay
            if (!overlay)
                return
            const pos = root.mapToItem(overlay, dragHandler.centroid.position.x, dragHandler.centroid.position.y)
            x = pos.x - width / 2
            y = pos.y - height / 2
        }

        Component.onCompleted: {
            if (Overlay.overlay)
                parent = Overlay.overlay
        }

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: Theme.primaryColor

            Text {
                id: dragCount
                anchors.centerIn: parent
                text: root._dragItemIds.length
                color: Theme.onPrimaryColor
                font.pixelSize: 13
            }
        }
    }

    // Scrolls while the pointer is held near the top or bottom edge during a rubber band.
    Timer {
        interval: 16
        repeat: true
        running: dragHandler.active && !root._itemDrag

        onTriggered: {
            const bottomStart = root.height - root.autoScrollEdge
            let speed = 0
            if (root._pointerViewportY < root.autoScrollEdge)
                speed = -Math.min(1, (root.autoScrollEdge - root._pointerViewportY) / root.autoScrollEdge)
            else if (root._pointerViewportY > bottomStart)
                speed = Math.min(1, (root._pointerViewportY - bottomStart) / root.autoScrollEdge)
            if (speed === 0)
                return

            const minY = root.originY - root.topMargin
            const maxY = Math.max(minY, root.originY + root.contentHeight - root.height + root.bottomMargin)
            const contentY = root._clamp(root.contentY + speed * root.autoScrollMaxSpeed, minY, maxY)
            if (contentY === root.contentY)
                return

            // The pointer has not moved, so it moved along with the content.
            root._bandY += contentY - root.contentY
            root.contentY = contentY
            root._updateBand()
        }
    }

    Rectangle {
        id: rubberBand

        visible: dragHandler.active && !root._itemDrag
        z: 100
        x: Math.min(root._bandPressX, root._clamp(root._bandX, 0, root.cellWidth * root.columns))
        y: Math.min(root._bandPressY, root._clamp(root._bandY, 0, root.contentHeight))
        width: Math.abs(root._clamp(root._bandX, 0, root.cellWidth * root.columns) - root._bandPressX)
        height: Math.abs(root._clamp(root._bandY, 0, root.contentHeight) - root._bandPressY)
        color: Qt.alpha(root.selectionColor, 0.12)
        border.width: 1
        border.color: Qt.alpha(root.selectionColor, 0.6)
    }

    ScrollBar.vertical: ScrollBar {
        policy: ScrollBar.AsNeeded
    }

    delegate: Item {
        id: cell

        required property var itemId
        required property string name
        required property int status
        required property int type
        required property int iconType
        required property url thumbnailSource
        required property color folderColor
        required property real progress

        readonly property bool selected: root._key(cell.itemId) in root._selected
        readonly property bool dropTarget: root._dropFolderId !== null
                && root._key(cell.itemId) === root._key(root._dropFolderId)
        // A negative progress means bytes have not been reported yet, so an upload still spins.
        readonly property bool transferring: cell.type !== ItemType.folder
                && (cell.progress >= 0
                    || cell.status === ItemStatus.pendingUpload
                    || cell.status === ItemStatus.uploading)

        width: root.cellWidth
        height: root.cellHeight

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 8
            visible: cell.selected || cell.dropTarget
            color: Qt.alpha(root.selectionColor, 0.18)
            border.width: 1
            border.color: Qt.alpha(root.selectionColor, 0.5)
        }

        Item {
            id: iconBox

            x: (cell.width - root.iconSize) / 2
            y: root.cellPadding
            width: root.iconSize
            height: root.iconSize

            FolderIcon {
                id: folderIcon
                anchors.fill: parent
                visible: cell.type === ItemType.folder
                color: cell.folderColor.valid ? cell.folderColor : root.defaultFolderColor
                frontColor: Qt.colorEqual(folderIcon.color, Theme.folderIconBackgroundColor)
                        ? Theme.folderIconFrontColor
                        : Qt.tint(folderIcon.color, Qt.rgba(1, 1, 1, 0.45))
            }

            Image {
                anchors.fill: parent
                visible: cell.type !== ItemType.folder
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                // Decode at the size it is shown at, not at the size of the original.
                sourceSize.width: root.iconSize
                sourceSize.height: root.iconSize
                source: {
                    switch (iconType) {
                        case IconType.file:
                            return Qt.resolvedUrl("../icons/img_file.png")
                        case IconType.pdf:
                            return Qt.resolvedUrl("../icons/img_pdf.png")
                        case IconType.document:
                            return Qt.resolvedUrl("../icons/img_word.png")
                        case IconType.textFile:
                        case IconType.markdown:
                            return Qt.resolvedUrl("../icons/img_text_file.png")
                        case IconType.image:
                        case IconType.video:
                        case IconType.audio:
                            return cell.thumbnailSource
                        case IconType.folder:
                            return ""
                        default:
                            return root.unknownIconSource
                    }
                }
            }
        }

        Text {
            x: root.cellPadding / 2 + 20
            y: iconBox.y + iconBox.height + root.labelSpacing
            width: cell.width - root.cellPadding - 40
            height: root.labelHeight

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignTop
            wrapMode: Text.WrapAnywhere
            maximumLineCount: 2
            elide: Text.ElideRight

            color: root.textColor
            font.pixelSize: root.labelPixelSize
            text: cell.name
        }

        Text {
            x: 4
            y: iconBox.y + iconBox.height + root.labelSpacing

            color: root.textColor
            font.pixelSize: 20
            font.family: iconFontFamily
            visible: cell.type !== ItemType.folder && cell.status !== ItemStatus.availableOffline
                    && !cell.transferring
            text: onlineOnlyGlyph
        }

        AnemoneoCircularProgressBar {
            x: 4
            y: iconBox.y + iconBox.height + root.labelSpacing
            width: 20
            height: 20
            visible: cell.transferring
            indeterminate: cell.progress < 0
            progress: Math.max(0, cell.progress)
            color: root.textColor
        }


    }
}
