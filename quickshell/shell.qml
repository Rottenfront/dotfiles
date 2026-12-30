import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules
import qs.services as Services

ShellRoot {
    id: root

    property bool barVisible: true

    NotificationWidget {}
    Visualizer {
        id: musicVis
    }
    OsdWindow {}
    KeyboardOsd {}
    MusicPopup {}
    NotificationPanel {}
    ClipboardPicker {}
    RoutePicker {}
    Variants {
        id: bars

        model: Quickshell.screens

        BarWindow {
            required property ShellScreen modelData

            barVisible: root.barVisible
            screen: modelData
        }
    }
    IpcHandler {
        function toggle(): void {
            const monitorName = Services.Hyprland.focusedMonitor?.name
            const focusedBar = bars.instances.find(bar => bar.screen?.name === monitorName) ?? bars.instances[0]
            const openBar = bars.instances.find(bar => bar.controlCenter?.opened)
            if (openBar && openBar !== focusedBar)
                openBar.controlCenter.close()
            focusedBar?.toggleControlCenter()
        }

        target: "ctrl"
    }
    IpcHandler {
        function toggle(): void {
            musicVis.visible = !musicVis.visible
        }

        target: "musicVis"
    }
    IpcHandler {
        function close(): void {
            Services.Panels.notificationsOpen = false
        }

        function toggle(): void {
            Services.Panels.toggleNotifications()
        }

        target: "notifications"
    }
    IpcHandler {
        function close(): void {
            Services.Panels.clipboardOpen = false
        }

        function toggle(): void {
            Services.Panels.toggleClipboard()
        }

        target: "clipboard"
    }
    IpcHandler {
        function toggle(): void {
            Services.Panels.toggleRoutes()
        }

        target: "routes"
    }
    IpcHandler {
        function close(): void {
            Services.Panels.musicOpen = false
        }

        function toggle(): void {
            Services.Panels.toggleMusic()
        }

        target: "music"
    }
    IpcHandler {
        function hide(): void {
            root.barVisible = false
        }

        function show(): void {
            root.barVisible = true
        }

        function toggle(): void {
            root.barVisible = !root.barVisible
        }

        target: "bar"
    }
}
