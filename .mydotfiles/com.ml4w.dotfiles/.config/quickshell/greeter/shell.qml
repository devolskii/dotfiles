//@ pragma ShellId qs-greeter
// Login screen for greetd, run inside a minimal Hyprland (see hyprland.lua).
// A session lock gives one full-screen, keyboard-exclusive surface per monitor.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    settings.watchFiles: false

    GreeterContext {
        id: greeterContext
        // greetd starts the user's session once the greeter exits.
        onLaunched: {
            lock.locked = false;
            Qt.quit();
        }
    }

    WlSessionLock {
        id: lock
        locked: true

        onLockedChanged: if (!locked) Qt.quit()

        WlSessionLockSurface {
            id: surface
            color: Theme.surface

            GreeterSurface {
                anchors.fill: parent
                context: greeterContext
                monitor: surface.screen?.name ?? ""
            }
        }
    }
}
