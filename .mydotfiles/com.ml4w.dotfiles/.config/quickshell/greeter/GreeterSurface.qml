import QtQuick
import QtQuick.Effects
import Quickshell

Item {
    id: root
    required property GreeterContext context
    required property string monitor

    // Layout is designed for 1080p and scales with the monitor.
    readonly property real unit: Math.max(0.4, height / 1080)
    readonly property bool multiUser: context.users.length > 1

    // ---- Background -------------------------------------------------------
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
        // This monitor's wallpaper, or the last one set if it has none.
        property bool useShared: false
        source: "file:///var/lib/qs-greeter/wallpaper" + (useShared || !root.monitor ? "" : "-" + root.monitor) + ".jpg"
        onStatusChanged: if (status === Image.Error && !useShared) Qt.callLater(() => useShared = true)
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
        y: parent.height * 0.33
        spacing: 16 * root.unit

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 184 * root.unit
            height: width
            radius: width / 2
            color: "transparent"
            border.width: 3 * root.unit
            border.color: Theme.accent

            Avatar {
                anchors.centerIn: parent
                width: 168 * root.unit
                height: width
                userName: root.context.user
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.context.user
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
            text: root.context.authenticating ? "Signing in…" : root.context.errorText
            color: root.context.authenticating ? Theme.textDim : Theme.danger
            font { family: "Fira Sans"; pixelSize: 15 * root.unit; weight: Font.Medium }
        }
    }

    // ---- Bottom-left: switch user (only with several accounts) ------------
    Rectangle {
        visible: root.multiUser
        anchors { left: parent.left; bottom: parent.bottom; margins: 32 * root.unit }
        width: switchLabel.implicitWidth + 32 * root.unit
        height: 40 * root.unit
        radius: height / 2
        color: switchMouse.containsMouse ? Qt.alpha(Theme.accent, 0.3) : Qt.alpha(Theme.panel, 0.6)

        Text {
            id: switchLabel
            anchors.centerIn: parent
            text: "Switch user"
            color: Theme.text
            font { family: "Fira Sans"; pixelSize: 15 * root.unit; weight: Font.Medium }
        }
        MouseArea {
            id: switchMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.context.cycleUser(); input.forceActiveFocus(); }
        }
    }

    // ---- Bottom-right: power ----------------------------------------------
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 32 * root.unit }
        spacing: 12 * root.unit

        Repeater {
            model: [
                { label: "Sleep", cmd: ["systemctl", "suspend"],
                  icon: "M9.37 5.51A7.35 7.35 0 0 0 9.1 7.5c0 4.08 3.32 7.4 7.4 7.4.68 0 1.35-.09 1.99-.27A7.014 7.014 0 0 1 12 19c-3.86 0-7-3.14-7-7 0-2.93 1.81-5.45 4.37-6.49zM12 3a9 9 0 1 0 9 9c0-.46-.04-.92-.1-1.36a5.389 5.389 0 0 1-4.4 2.26 5.403 5.403 0 0 1-3.14-9.8c-.44-.06-.9-.1-1.36-.1z" },
                { label: "Restart", cmd: ["systemctl", "reboot"],
                  icon: "M17.65 6.35C16.2 4.9 14.21 4 12 4c-4.42 0-7.99 3.58-7.99 8s3.57 8 7.99 8c3.73 0 6.84-2.55 7.73-6h-2.08c-.82 2.33-3.04 4-5.65 4-3.31 0-6-2.69-6-6s2.69-6 6-6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35z" },
                { label: "Shut down", cmd: ["systemctl", "poweroff"],
                  icon: "M13 3h-2v10h2V3zm4.83 2.17l-1.42 1.42C17.99 7.86 19 9.81 19 12c0 3.87-3.13 7-7 7s-7-3.13-7-7c0-2.19 1.01-4.14 2.58-5.42L6.17 5.17C4.23 6.82 3 9.26 3 12c0 4.97 4.03 9 9 9s9-4.03 9-9c0-2.74-1.23-5.18-3.17-6.83z" }
            ]

            Column {
                required property var modelData
                spacing: 6 * root.unit

                RoundButton {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 44 * root.unit
                    height: width
                    baseColor: Qt.alpha(Theme.panel, 0.6)
                    iconColor: Theme.text
                    icon: modelData.icon
                    onClicked: Quickshell.execDetached(modelData.cmd)
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData.label
                    color: Theme.textDim
                    font { family: "Fira Sans"; pixelSize: 12 * root.unit; weight: Font.Medium }
                }
            }
        }
    }
}
