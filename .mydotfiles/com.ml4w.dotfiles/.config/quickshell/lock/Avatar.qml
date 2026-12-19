// ~/.face, then ~/.face.icon, then the user's initial.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

ClippingRectangle {
    id: root
    property string userName
    readonly property var candidates: [".face", ".face.icon"].map(f => Quickshell.env("HOME") + "/" + f)
    property int candidate: 0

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

    // Probes for the first file that exists.
    FileView {
        path: root.candidates[root.candidate] ?? ""
        printErrors: false
        onLoaded: image.source = "file://" + path
        onLoadFailed: if (root.candidate < root.candidates.length - 1) Qt.callLater(() => root.candidate++)
    }
}
