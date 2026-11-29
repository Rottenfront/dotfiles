pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.config
import qs.modules
import qs.theme

ShellRoot {
    id: root

    readonly property bool busy: (pam.active && !pam.responseRequired) || retryDelay.running
    property string feedback: ""
    property string pendingPassword: ""
    property bool pendingResponse: false
    readonly property bool preview: Quickshell.env("QS_LOCK_PREVIEW") === "1"
    readonly property string prompt: pam.responseRequired ? pam.message : "Password"
    readonly property bool responseVisible: pam.responseRequired && pam.responseVisible
    readonly property string userName: Quickshell.env("USER") || Quickshell.env("LOGNAME") || "User"

    signal clearInputs

    function power(action: string): void {
        clearInputs()
        if (preview) {
            feedback = "Preview — power actions are disabled"
            return
        }
        // Suspend only after the compositor confirms every output is locked.
        if (!sessionLock.secure || powerProcess.running)
            return
        if (action === "suspend" || action === "reboot" || action === "poweroff")
            powerProcess.exec(["systemctl", action])
    }

    function submit(password: string): void {
        if (busy || !password.length)
            return
        clearInputs()
        if (preview) {
            feedback = "Preview — authentication is disabled"
            return
        }
        feedback = ""
        if (pam.active && pam.responseRequired) {
            pam.respond(password)
        } else {
            pendingPassword = password
            pendingResponse = true
            if (!pam.start()) {
                pendingPassword = ""
                pendingResponse = false
                feedback = "Could not start authentication"
            }
        }
    }

    PamContext {
        id: pam

        // Reuse the system's screen-lock policy, including NixOS's PAM helper.
        config: Config.lockPamService

        onCompleted: result => {
            root.pendingPassword = ""
            root.pendingResponse = false
            root.clearInputs()
            if (result === PamResult.Success) {
                sessionLock.locked = false
                Qt.callLater(() => Qt.quit())
            } else {
                root.feedback = result === PamResult.Error ? "Authentication unavailable — check PAM configuration" : "Authentication failed. Try again."
                retryDelay.restart()
            }
        }
        onPamMessage: {
            if (responseRequired && root.pendingResponse) {
                const password = root.pendingPassword
                root.pendingPassword = ""
                root.pendingResponse = false
                respond(password)
            } else if (messageIsError) {
                root.feedback = message
            }
        }
    }
    Timer {
        id: retryDelay

        interval: 1500
    }
    Process {
        id: powerProcess

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 || exitStatus !== 0)
                root.feedback = "Power action failed"
        }
    }
    WlSessionLock {
        id: sessionLock

        locked: !root.preview

        WlSessionLockSurface {
            color: "black"

            LockContent {
                anchors.fill: parent
                controller: root
            }
        }
    }
    LazyLoader {
        active: root.preview

        FloatingWindow {
            color: "black"
            implicitHeight: 680
            implicitWidth: 960
            title: "Lock screen preview"

            LockContent {
                anchors.fill: parent
                controller: root

                Keys.onEscapePressed: Qt.quit()
            }
        }
    }
}
