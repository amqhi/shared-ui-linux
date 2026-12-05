import QtQuick
import QtQuick.Shapes

// Ring shown in place of the online-only glyph while a file is uploading or downloading.
// progress is 0..1. indeterminate draws a spinning arc instead, for the stretch before a fraction exists.
Item {
    id: root

    property real progress: 0
    property bool indeterminate: false
    property color color: Theme.primaryColor
    property color trackColor: Qt.alpha(color, 0.28)
    property real strokeWidth: 2

    implicitWidth: 20
    implicitHeight: 20

    readonly property real _radius: Math.max(0, Math.min(width, height) / 2 - strokeWidth / 2)
    readonly property real _centerX: width / 2
    readonly property real _centerY: height / 2
    readonly property real _sweep: Math.min(359.9, Math.max(0, progress) * 360)

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.trackColor
            strokeWidth: root.strokeWidth
            capStyle: ShapePath.FlatCap

            PathAngleArc {
                centerX: root._centerX
                centerY: root._centerY
                radiusX: root._radius
                radiusY: root._radius
                startAngle: 0
                sweepAngle: 359.9
            }
        }
    }

    Shape {
        anchors.fill: parent
        visible: !root.indeterminate && root._sweep > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root._centerX
                centerY: root._centerY
                radiusX: root._radius
                radiusY: root._radius
                startAngle: -90
                sweepAngle: root._sweep
            }
        }
    }

    Shape {
        id: spinner

        anchors.fill: parent
        visible: root.indeterminate
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root._centerX
                centerY: root._centerY
                radiusX: root._radius
                radiusY: root._radius
                startAngle: -90
                sweepAngle: 100
            }
        }

        RotationAnimation on rotation {
            running: root.visible && root.indeterminate
            from: 0
            to: 360
            duration: 900
            loops: Animation.Infinite
        }
    }
}
