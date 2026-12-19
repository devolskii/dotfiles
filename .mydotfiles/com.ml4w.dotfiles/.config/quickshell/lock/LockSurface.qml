import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root
    required property LockContext context
    required property AudioLevels audio

    readonly property string userName: Quickshell.env("USER") ?? ""
    // Layout is designed for 1080p and scales with the monitor.
    readonly property real unit: Math.max(0.4, height / 1080)

    // ---- Background -------------------------------------------------------
    FileView {
        id: wallpaperPath
        path: Quickshell.env("HOME") + "/.cache/ml4w/hyprland-dotfiles/current_wallpaper"
        blockLoading: true
        printErrors: false
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.accentContainer }
            GradientStop { position: 1; color: Theme.surface }
        }
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        visible: false
        source: {
            const p = wallpaperPath.text().trim();
            return p ? "file://" + p.split("/").map(encodeURIComponent).join("/") : "";
        }
        sourceSize.height: 1080
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        visible: wallpaper.status === Image.Ready
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: 48
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.surface, 0.45)
    }

    // Clicking anywhere returns the keyboard to the password field.
    MouseArea {
        anchors.fill: parent
        onClicked: input.forceActiveFocus()
    }

    // ---- Clock ------------------------------------------------------------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.09

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            color: Theme.accentLight
            font { family: "Fira Sans"; pixelSize: 132 * root.unit; weight: Font.DemiBold }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.date, "dddd, MMMM d")
            color: Theme.text
            font { family: "Fira Sans"; pixelSize: 28 * root.unit; weight: Font.Medium }
        }
    }

    // ---- User and password ------------------------------------------------
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.3
        spacing: 16 * root.unit

        VisualizerRing {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 296 * root.unit
            height: width
            audio: root.audio
            innerRadius: 94 * root.unit
            barWidth: 5 * root.unit
            color: Theme.accent

            Avatar {
                anchors.centerIn: parent
                width: 168 * root.unit
                height: width
                userName: root.userName
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.userName
            textFormat: Text.PlainText
            color: Theme.text
            font { family: "Fira Sans"; pixelSize: 28 * root.unit; weight: Font.DemiBold }
        }

        Rectangle {
            id: pill
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340 * root.unit
            height: 46 * root.unit
            radius: height / 2
            color: Qt.alpha(Theme.panel, 0.7)
            border.width: 2
            border.color: root.context.errorText !== "" ? Theme.danger
                : root.context.authenticating || input.activeFocus ? Theme.accent : Qt.alpha(Theme.accent, 0.45)
            Behavior on border.color { ColorAnimation { duration: 150 } }

            transform: Translate { id: shake }
            SequentialAnimation {
                id: shakeAnimation
                NumberAnimation { target: shake; property: "x"; to: -12; duration: 50 }
                NumberAnimation { target: shake; property: "x"; to: 12; duration: 80 }
                NumberAnimation { target: shake; property: "x"; to: -8; duration: 70 }
                NumberAnimation { target: shake; property: "x"; to: 0; duration: 60 }
            }
            Connections {
                target: root.context
                function onFailed() { shakeAnimation.restart(); }
            }

            TextInput {
                id: input
                anchors { fill: parent; leftMargin: 20 * root.unit; rightMargin: 52 * root.unit }
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                focus: true
                echoMode: TextInput.Password
                passwordCharacter: "•"
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                readOnly: root.context.authenticating
                color: Theme.text
                opacity: readOnly ? 0.5 : 1
                selectionColor: Theme.accent
                // "•" is a small glyph, so the dots need a larger size than the placeholder.
                font { family: "Fira Sans"; pixelSize: (text === "" ? 16 : 26) * root.unit; letterSpacing: text === "" ? 0 : 1 }

                // The password lives in the context so all monitors stay in sync.
                onTextChanged: root.context.password = text
                Connections {
                    target: root.context
                    function onPasswordChanged() { input.text = root.context.password; }
                }
                onAccepted: root.context.submit()
                Keys.onEscapePressed: if (!readOnly) clear()
                Component.onCompleted: {
                    text = root.context.password;
                    forceActiveFocus();
                }
            }

            Text {
                anchors.fill: input
                verticalAlignment: Text.AlignVCenter
                visible: input.text === ""
                text: "Password"
                color: Qt.alpha(Theme.textDim, 0.75)
                font: input.font
            }

            RoundButton {
                anchors { right: parent.right; rightMargin: 6 * root.unit; verticalCenter: parent.verticalCenter }
                width: 34 * root.unit
                height: width
                visible: !root.context.authenticating
                enabled: input.text !== ""
                baseColor: Theme.accent
                hoverColor: Theme.accentLight
                iconColor: Theme.accentText
                icon: "M4 11v2h12.2l-5.6 5.6L12 20l8-8-8-8-1.4 1.4L16.2 11z"
                onClicked: root.context.submit()
            }

            // Spinner
            Item {
                anchors { right: parent.right; rightMargin: 12 * root.unit; verticalCenter: parent.verticalCenter }
                width: 22 * root.unit
                height: width
                visible: root.context.authenticating

                Repeater {
                    model: 8
                    Rectangle {
                        required property int index
                        width: 4 * root.unit
                        height: width
                        radius: width / 2
                        color: Theme.accent
                        opacity: (index + 1) / 8
                        x: parent.width / 2 - width / 2 + Math.cos(index * Math.PI / 4) * parent.width * 0.4
                        y: parent.height / 2 - height / 2 + Math.sin(index * Math.PI / 4) * parent.height * 0.4
                    }
                }
                RotationAnimator on rotation {
                    running: root.context.authenticating
                    from: 0
                    to: 360
                    duration: 900
                    loops: Animation.Infinite
                }
            }
        }

        // Fixed height, so messages do not move the layout.
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 480 * root.unit
            height: 40 * root.unit
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: root.context.authenticating ? "Checking password…" : root.context.errorText
            color: root.context.authenticating ? Theme.textDim : Theme.danger
            font { family: "Fira Sans"; pixelSize: 15 * root.unit; weight: Font.Medium }
        }
    }

    // ---- Media ------------------------------------------------------------
    NowPlaying {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 48 * root.unit }
        scale: root.unit
        transformOrigin: Item.Bottom
    }
}
