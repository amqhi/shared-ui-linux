import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property alias sidebarWidth: sidebar.width
    property alias sidebarToolbar: sidebarToolbar.data
    property alias sidebarBody: sidebarBody.data
    property alias centerWidth: center.width
    property alias centerToolbar: centerToolbar.data
    property alias centerBody: centerBody.data
    property real centerToolbarMarginStart: 0
    property real centerToolbarMarginEnd: 0

    property alias contentToolbar: contentToolbar.data
    property real contentToolbarMarginStart: 0
    property real contentToolbarMarginEnd: 0
    property alias contentBody: contentBody.data

    property real sidebarMinimumWidth: 100
    property real sidebarMaximumWidth: 480
    property real sidebarResizeStartWidth: 0

    property real centerMinimumWidth: 100
    property real centerMaximumWidth: 480
    property real centerResizeStartWidth: 0

    property bool sidebarVisible: true
    property bool centerVisible: true


    // Animate the content offset independently of the window width.
    // This prevents window resizing from triggering content animations.
    readonly property real targetContentLeftOffset:
        (sidebarVisible ? sidebarWidth : 0)
        + (centerVisible ? centerWidth : 0)

    // Disable animations while resizing panels to keep dragging responsive.
    property real animatedContentLeftOffset: targetContentLeftOffset

    Behavior on animatedContentLeftOffset {
        enabled: !resizeDrag.active && !centerResizeDrag.active

        NumberAnimation {
            duration: 250
            easing.type: Easing.InOutCubic
        }
    }

    // Sidebar
    Rectangle {
        id: sidebar
        width: root.sidebarWidth
        height: parent.height
        x: root.sidebarVisible ? 0 : -root.sidebarWidth
        color: Theme.surfaceColor

        Behavior on x {
            NumberAnimation {
                duration: 250
                easing.type: Easing.InOutCubic
            }
        }

        ColumnLayout {
            anchors.fill: parent
            // Because of sidebar's divider's width is 1
            anchors.rightMargin: 1
            spacing: 0

            // Sidebar toolbar
            Item {
                id: sidebarToolbar

                Layout.fillWidth: true
                Layout.preferredHeight: 48
            }

            // Sidebar body
            Item {
                id: sidebarBody

                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }

        Rectangle {
            // Actual showing divider of sidebar, resizing is in sidebarResizeHandleArea
            id: sidebarResizeHandle
            width: 1
            height: parent.height
            anchors.right: parent.right
            color: Theme.dividerColor
        }
    }


    Item {
        id: sidebarResizeHandleArea

        x: root.sidebarVisible ? root.sidebarWidth - 4 : -root.sidebarWidth - 4
        width: 8
        height: parent.height

        Behavior on x {
            enabled: !resizeDrag.active
            NumberAnimation {
                duration: 250
                easing.type: Easing.InOutCubic
            }
        }

        HoverHandler {
            id: resizeHover
            cursorShape: Qt.SplitHCursor
        }

        DragHandler {
            id: resizeDrag
            target: null
            enabled: root.sidebarVisible
            margin: 4
            dragThreshold: 2
            xAxis.enabled: true
            yAxis.enabled: false
            cursorShape: Qt.SplitHCursor
            onActiveChanged: {
                if (active)
                    root.sidebarResizeStartWidth = root.sidebarWidth
            }
            onTranslationChanged: {
                if (!active)
                    return
                root.sidebarWidth = Math.max(root.sidebarMinimumWidth,
                                              Math.min(root.sidebarMaximumWidth,
                                                       root.sidebarResizeStartWidth + activeTranslation.x))
            }
        }
    }

    // Center
    Item {
        id: center
        visible: root.centerVisible
        x: root.sidebarVisible ? root.sidebarWidth : 0

        width: 240
        height: parent.height

        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            anchors.rightMargin: 1

            Item {
                id: centerToolbar

                Layout.fillWidth: true
                Layout.preferredHeight: 48
                Layout.leftMargin: root.centerToolbarMarginStart
                Layout.rightMargin: root.centerToolbarMarginEnd
                Behavior on Layout.leftMargin {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Item {
                id: centerBody

                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }

        Rectangle {
            // Actual showing divider of center, resizing is in centerResizeHandleArea
            id: centerResizeHandle
            width: 1
            height: parent.height
            anchors.right: parent.right
            color: Theme.dividerColor
        }

        Behavior on x {
            enabled: !resizeDrag.active && !centerResizeDrag.active
            NumberAnimation {
                duration: 250
                easing.type: Easing.InOutCubic
            }
        }
    }

    Item {
        id: centerResizeHandleArea

        x: (root.sidebarVisible ? root.sidebarWidth : 0) + (root.centerVisible ? root.centerWidth - 4 : -root.centerWidth - 4)
        width: 8
        height: parent.height

        Behavior on x {
            enabled: !resizeDrag.active && !centerResizeDrag.active
            NumberAnimation {
                duration: 250
                easing.type: Easing.InOutCubic
            }
        }

        HoverHandler {
            id: centerResizeHover
            cursorShape: Qt.SplitHCursor
        }

        DragHandler {
            id: centerResizeDrag
            target: null
            enabled: root.centerVisible
            margin: 4
            dragThreshold: 2
            xAxis.enabled: true
            yAxis.enabled: false
            cursorShape: Qt.SplitHCursor
            onActiveChanged: {
                if (active)
                    root.centerResizeStartWidth = root.centerWidth
            }
            onTranslationChanged: {
                if (!active)
                    return
                root.centerWidth = Math.max(root.centerMinimumWidth,
                    Math.min(root.centerMaximumWidth,
                        root.centerResizeStartWidth + activeTranslation.x))
            }
        }
    }

    // Content
    Item {
        id: content

        readonly property real leftOffset: (root.sidebarVisible ? root.sidebarWidth : 0)
            + (root.centerVisible ? root.centerWidth : 0)

        x: root.animatedContentLeftOffset
        width: Math.max(0, root.width - x)
        height: parent.height

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Item {
                id: contentToolbar

                Layout.fillWidth: true
                Layout.preferredHeight: 48
                Layout.leftMargin: root.contentToolbarMarginStart
                Layout.rightMargin: root.contentToolbarMarginEnd
                Behavior on Layout.leftMargin {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Item {
                id: contentBody

                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}