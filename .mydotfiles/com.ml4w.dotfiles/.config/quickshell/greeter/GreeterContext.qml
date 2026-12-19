// Login state shared by the surfaces on every monitor; talks to greetd.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd

Scope {
    id: root

    signal failed
    // Emitted once greetd has accepted the session; the greeter must then exit.
    signal launched

    // The command greetd runs as the user once they are logged in.
    readonly property var sessionCommand: ["/bin/sh", "-lc", "exec uwsm start hyprland.desktop"]

    property var users: []
    property int userIndex: 0
    readonly property string user: users[userIndex] ?? ""

    property string password: ""
    property bool authenticating: false
    property string errorText: ""
    property bool responded: false

    onPasswordChanged: if (password !== "") errorText = ""

    function cycleUser() {
        if (authenticating || users.length < 2)
            return;
        userIndex = (userIndex + 1) % users.length;
        password = "";
        errorText = "";
    }

    function submit() {
        if (authenticating || password === "" || user === "")
            return;
        if (!Greetd.available) {
            errorText = "greetd is not running";
            return;
        }
        errorText = "";
        responded = false;
        authenticating = true;
        Greetd.createSession(user);
    }

    function fail(text) {
        authenticating = false;
        password = "";
        errorText = text;
        if (Greetd.state !== GreetdState.Inactive)
            Greetd.cancelSession();
        failed();
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) {
                if (error && message !== "")
                    root.errorText = message;
                return;
            }
            // Only the password prompt is handled; anything further (an
            // expired password, a second factor) needs a text console.
            if (root.responded) {
                root.fail(message !== "" ? message + " (use a text console: Ctrl+Alt+F2)"
                                         : "Additional login step required");
                return;
            }
            root.responded = true;
            Greetd.respond(root.password);
        }

        function onAuthFailure(message) {
            root.fail(message !== "" && !/authentication failure/i.test(message)
                      ? message : "Incorrect password. Try again.");
        }

        function onError(error) {
            root.fail("Login error: " + error);
        }

        function onReadyToLaunch() {
            root.password = "";
            Greetd.launch(root.sessionCommand, [], false);
        }

        function onLaunched() {
            root.launched();
        }
    }

    // Human accounts: a real shell and a regular UID.
    FileView {
        path: "/etc/passwd"
        blockLoading: true
        onLoaded: {
            const list = [];
            for (const line of text().split("\n")) {
                const f = line.split(":");
                const uid = parseInt(f[2]);
                if (f.length >= 7 && uid >= 1000 && uid < 60000 && !/(nologin|false)$/.test(f[6]))
                    list.push(f[0]);
            }
            root.users = list;
            root.pickDefault();
        }
    }

    // Written by the user's sync script, so it names the account in use.
    FileView {
        id: lastUser
        path: "/var/lib/qs-greeter/user"
        blockLoading: true
        printErrors: false
        onLoaded: root.pickDefault()
    }

    function pickDefault() {
        const last = lastUser.text().trim();
        const i = users.indexOf(last);
        if (i >= 0)
            userIndex = i;
    }
}
