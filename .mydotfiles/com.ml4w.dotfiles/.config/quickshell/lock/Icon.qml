// Vector icon on a 24x24 grid, so no icon font is needed.
import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property string path
    property color color: "white"
    property real size: 24
    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.color
            PathSvg { path: root.path }
        }
    }
}
