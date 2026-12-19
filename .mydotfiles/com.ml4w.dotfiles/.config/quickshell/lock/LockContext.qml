// Authentication state, shared by the surfaces on every monitor.
import QtQuick
import Quickshell
import Quickshell.Services.Pam

Scope {
    id: root

    signal unlocked
    signal failed

    property string password: ""
    property bool authenticating: false
    property string errorText: ""
    // Informational text from PAM, e.g. pam_faillock's "account is locked".
    property string pamNotice: ""

    onPasswordChanged: if (password !== "") errorText = ""

    function submit() {
        // Empty submissions are ignored: they would count towards faillock.
        if (authenticating || password === "")
            return;
        errorText = "";
        pamNotice = "";
        authenticating = true;
        if (!pam.start())
            fail("Could not start authentication");
    }

    function fail(text) {
        if (!authenticating)
            return;
        authenticating = false;
        password = "";
        errorText = text;
        failed();
    }

    PamContext {
        id: pam
        config: "login"

        onPamMessage: {
            if (responseRequired)
                respond(root.password);
            else if (message !== "")
                root.pamNotice = message;
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.authenticating = false;
                root.password = "";
                root.unlocked();
            } else if (root.pamNotice !== "") {
                root.fail(root.pamNotice);
            } else if (result === PamResult.Failed) {
                root.fail("Incorrect password. Try again.");
            } else if (result === PamResult.MaxTries) {
                root.fail("Too many attempts. Try again later.");
            } else {
                root.fail("Authentication error");
            }
        }

        onError: error => root.fail("Authentication error: " + PamError.toString(error))
    }
}
