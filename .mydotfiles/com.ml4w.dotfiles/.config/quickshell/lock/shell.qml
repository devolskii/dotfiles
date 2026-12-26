//@ pragma ShellId qs-lock
// Session lock. Run with: quickshell -n -p ~/.config/quickshell/lock/shell.qml
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    // Never hot-reload while the session is locked.
    settings.watchFiles: false

    LockContext {
        id: authContext
        // Release the lock before exiting; exiting while locked leaves the
        // compositor on its "lock screen died" fallback.
        onUnlocked: {
            lock.locked = false;
            Qt.quit();
        }
    }

    AudioLevels { id: audioLevels }
    Wallpapers { id: wallpapers }

    WlSessionLock {
        id: lock
        locked: true

        // Also covers the compositor refusing the lock (another locker is active).
        onLockedChanged: if (!locked) Qt.quit()

        WlSessionLockSurface {
            id: surface
            color: Theme.surface

            LockSurface {
                anchors.fill: parent
                context: authContext
                audio: audioLevels
                wallpaperPath: wallpapers.pathFor(surface.screen?.name ?? "")
            }
        }
    }
}
