import QtQuick
import QtQuick.Shapes

// Two-layer folder icon drawn from folder_back.svg and folder_front.svg (viewBox 64x52).
// It is drawn as vector paths, so it is tinted by color alone and needs no offscreen layer.
Item {
    id: root

    property color color: Theme.folderIconBackgroundColor
    // Callers that pass their own folder color should pass a matching frontColor.
    // The theme pair is only the default.
    property color frontColor: Theme.folderIconFrontColor

    // TODO: Icon on the folder (FolderMetadata icon_id, icon_color).

    readonly property real _viewBoxWidth: 64
    readonly property real _viewBoxHeight: 52
    readonly property real _scale: Math.min(width / _viewBoxWidth, height / _viewBoxHeight)

    implicitWidth: _viewBoxWidth
    implicitHeight: _viewBoxHeight

    Shape {
        // Keep the aspect ratio and center the icon in the item.
        x: (root.width - root._viewBoxWidth * root._scale) / 2
        y: (root.height - root._viewBoxHeight * root._scale) / 2
        width: root._viewBoxWidth
        height: root._viewBoxHeight
        scale: root._scale
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        // folder_back.svg
        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"

            PathSvg {
                path: "M0 5C0 2.23858 2.23858 0 5 0H16.4595C17.3743 0 18.2716 0.250995 19.0537 0.725655L25.2302 4.47434C26.0123 4.949 26.9096 5.2 27.8244 5.2H59C61.7614 5.2 64 7.43858 64 10.2V47C64 49.7614 61.7614 52 59 52H5C2.23858 52 0 49.7614 0 47V5Z"
            }
        }

        // folder_front.svg (rect y=10 height=42 rx=5)
        ShapePath {
            fillColor: root.frontColor
            strokeColor: "transparent"

            PathSvg {
                path: "M5 10H59C61.7614 10 64 12.2386 64 15V47C64 49.7614 61.7614 52 59 52H5C2.23858 52 0 49.7614 0 47V15C0 12.2386 2.23858 10 5 10Z"
            }
        }
    }
}
