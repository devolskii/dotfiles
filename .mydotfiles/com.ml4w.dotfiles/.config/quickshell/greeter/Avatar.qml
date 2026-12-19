// The user's synced avatar, or their initial.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

ClippingRectangle {
    id: root
    property string userName

    radius: width / 2
    color: Theme.accentContainer

    Text {
        anchors.centerIn: parent
        visible: image.status !== Image.Ready
        text: root.userName.charAt(0).toUpperCase()
        color: Theme.accentLight
        font.family: "Fira Sans"
        font.pixelSize: root.height * 0.45
    }

    Image {
        id: image
        anchors.fill: parent
        sourceSize: Qt.size(512, 512)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        mipmap: true
    }

    // Probe first, so a missing file shows the initial without a warning.
    FileView {
        path: root.userName ? "/var/lib/qs-greeter/face-" + root.userName : ""
        printErrors: false
        onLoaded: image.source = "file://" + path
        onLoadFailed: image.source = ""
    }
}
