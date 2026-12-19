import QtQuick

Rectangle {
    id: root
    property alias icon: glyph.path
    property alias iconColor: glyph.color
    property color baseColor: "transparent"
    property color hoverColor: Qt.alpha(Theme.accent, 0.3)
    signal clicked

    implicitWidth: 40
    implicitHeight: 40
    radius: height / 2
    color: mouse.containsMouse && enabled ? hoverColor : baseColor
    opacity: enabled ? 1 : 0.35
    scale: mouse.pressed ? 0.92 : 1
    Behavior on scale { NumberAnimation { duration: 80 } }
    Behavior on color { ColorAnimation { duration: 120 } }

    Icon {
        id: glyph
        anchors.centerIn: parent
        size: root.height * 0.5
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
