pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.config

Singleton {
    id: root

    readonly property Toplevel activeToplevel: ToplevelManager.activeToplevel
    property var activeWorkspaceInfo: null
    property var addresses: []
    readonly property HyprlandMonitor focusedMonitor: Hyprland.focusedMonitor
    readonly property HyprlandWorkspace focusedWorkspace: Hyprland.focusedWorkspace
    readonly property int focusedWorkspaceId: focusedWorkspace?.id ?? 1
    property string keyboardLayout: "?"
    property bool keyboardLayoutInitialized: false
    property string keyboardLayoutName: "Unknown layout"
    property string keyboardLayoutRaw: ""
    property string keyboardName: ""
    property var layers: ({})
    readonly property var monitors: Hyprland.monitors
    property var monitorsInfo: []
    property var previousKeyboards: []
    property real screenH: focusedMonitor ? focusedMonitor.height : 0
    property real screenScale: focusedMonitor ? focusedMonitor.scale : 1
    property real screenW: focusedMonitor ? focusedMonitor.width : 0
    readonly property var toplevels: Hyprland.toplevels
    property var windowByAddress: ({})

    // parsed hyprctl data, defaults are empty
    property var windowList: []
    property var workspaceById: ({})
    property var workspaceIds: []
    readonly property var workspaces: Hyprland.workspaces
    property var workspacesInfo: []

    signal layoutChanged(string layoutName)
    signal lockKeysChanged(string message)
    signal stateChanged

    // largest window in a workspace
    function biggestWindowForWorkspace(workspaceId) {
        const windowsInThisWorkspace = root.windowList.filter(w => w.workspace.id === workspaceId)
        return windowsInThisWorkspace.reduce((maxWin, win) => {
            const maxArea = (maxWin?.size?.[0] ?? 0) * (maxWin?.size?.[1] ?? 0)
            const winArea = (win?.size?.[0] ?? 0) * (win?.size?.[1] ?? 0)
            return winArea > maxArea ? win : maxWin
        }, null)
    }

    // switch workspace safely
    function changeWorkspace(targetWorkspaceId) {
        root.dispatch("hl.dsp.focus({ workspace = " + targetWorkspaceId + " })")
    }

    function dispatch(request: string): void {
        Hyprland.dispatch(request)
    }

    // find most recently focused window in a workspace
    function focusedWindowForWorkspace(workspaceId) {
        const wsWindows = root.windowList.filter(w => w.workspace.id === workspaceId)
        if (wsWindows.length === 0)
            return null
        return wsWindows.reduce((best, win) => {
            const bestFocus = best?.focusHistoryID ?? Infinity
            const winFocus = win?.focusHistoryID ?? Infinity
            return winFocus < bestFocus ? win : best
        }, null)
    }

    function fullKeyboardLayoutName(layout: string): string {
        if (/^rulemak$/i.test(layout))
            return "Russian (Rulemak)"
        if (/^colemak$/i.test(layout))
            return "English (Colemak)"
        return layout
    }

    function handleKeyboardLayoutEvent(data: string): void {
        const separator = data.indexOf(",")
        if (separator < 0)
            return
        const name = data.slice(0, separator).trim()
        const layout = data.slice(separator + 1).trim()
        if (!name || !layout)
            return
        keyboardName = name
        setKeyboardLayout(layout)
    }

    // check if a workspace has any windows
    function isWorkspaceOccupied(id: int): bool {
        return Hyprland.workspaces.values.find(w => w?.id === id)?.lastIpcObject.windows > 0 || false
    }

    function refreshKeyboardDevices(): void {
        if (hyprctlDevices.running)
            return
        hyprctlDevices.layoutSnapshot = keyboardName + "\n" + keyboardLayoutRaw
        hyprctlDevices.running = true
    }

    function setKeyboardLayout(layout: string): void {
        const raw = layout.trim()
        if (!raw)
            return
        const name = fullKeyboardLayoutName(raw)
        const changed = keyboardLayoutInitialized && keyboardLayoutName !== name
        keyboardLayoutRaw = raw
        keyboardLayout = raw.toUpperCase().slice(0, 2)
        keyboardLayoutName = name
        keyboardLayoutInitialized = true
        if (changed)
            layoutChanged(name)
    }

    // update all hyprctl processes
    function updateAll() {
        getClients.running = true
        getLayers.running = true
        getMonitors.running = true
        getWorkspaces.running = true
        getActiveWorkspace.running = true
    }

    function updateKeyboardLayout(keyboards): void {
        const layouts = keyboards.filter(keyboard => typeof keyboard?.active_keymap === "string" && keyboard.active_keymap.trim())
        const keyboard = layouts.find(keyboard => keyboard.name === root.keyboardName) || layouts.find(keyboard => keyboard.main) || layouts[0]
        if (!keyboard)
            return
        keyboardName = keyboard.name || ""
        setKeyboardLayout(keyboard.active_keymap)
    }

    function updateKeyboardLocks(keyboards): void {
        const keyboard = keyboards.find(keyboard => keyboard?.main) ?? keyboards[0] ?? null
        const address = keyboard?.address
        const previous = previousKeyboards.find(device => device && (address ? device.address === address : device.name === keyboard?.name))
        previousKeyboards = keyboards
        if (!keyboard || !previous)
            return

        const changes = []
        if (typeof keyboard.capsLock === "boolean" && typeof previous.capsLock === "boolean" && keyboard.capsLock !== previous.capsLock)
            changes.push(keyboard.capsLock ? "Caps Lock On" : "Caps Lock Off")
        if (typeof keyboard.numLock === "boolean" && typeof previous.numLock === "boolean" && keyboard.numLock !== previous.numLock)
            changes.push(keyboard.numLock ? "Num Lock On" : "Num Lock Off")
        if (changes.length > 0)
            lockKeysChanged(changes.join("\n"))
    }

    // Populate the cached hyprctl state at startup.
    Component.onCompleted: {
        updateAll()
        refreshKeyboardDevices()
    }

    Timer {
        interval: Config.keyboardPollInterval
        repeat: true
        running: true

        onTriggered: root.refreshKeyboardDevices()
    }

    Process {
        id: hyprctlDevices

        property string layoutSnapshot: ""

        command: ["hyprctl", "devices", "-j"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                if (!this.text.trim())
                    return
                try {
                    const devices = JSON.parse(this.text)
                    const keyboards = Array.isArray(devices?.keyboards) ? devices.keyboards : []
                    if (hyprctlDevices.layoutSnapshot === root.keyboardName + "\n" + root.keyboardLayoutRaw)
                        root.updateKeyboardLayout(keyboards)
                    root.updateKeyboardLocks(keyboards)
                } catch (err) {
                    console.error("Failed to read keyboard devices:", err)
                }
            }
        }
    }
    Process {
        id: getClients

        command: ["hyprctl", "clients", "-j"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.windowList = JSON.parse(this.text)
                    let tempWinByAddress = {}
                    for (let win of root.windowList)
                        tempWinByAddress[win.address] = win
                    root.windowByAddress = tempWinByAddress
                    root.addresses = root.windowList.map(w => w.address)
                } catch (e) {
                    console.error("Failed to parse clients:", e)
                }
            }
        }
    }
    Process {
        id: getMonitors

        command: ["hyprctl", "monitors", "-j"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.monitorsInfo = JSON.parse(this.text)
                } catch (e) {
                    console.error("Failed to parse monitors:", e)
                }
            }
        }
    }
    Process {
        id: getLayers

        command: ["hyprctl", "layers", "-j"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.layers = JSON.parse(this.text)
                } catch (e) {
                    console.error("Failed to parse layers:", e)
                }
            }
        }
    }
    Process {
        id: getWorkspaces

        command: ["hyprctl", "workspaces", "-j"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.workspacesInfo = JSON.parse(this.text)
                    let map = {}
                    for (let ws of root.workspacesInfo)
                        map[ws.id] = ws
                    root.workspaceById = map
                    root.workspaceIds = root.workspacesInfo.map(ws => ws.id)
                } catch (e) {
                    console.error("Failed to parse workspaces:", e)
                }
            }
        }
    }
    Process {
        id: getActiveWorkspace

        command: ["hyprctl", "activeworkspace", "-j"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.activeWorkspaceInfo = JSON.parse(this.text)
                } catch (e) {
                    console.error("Failed to parse active workspace:", e)
                }
            }
        }
    }
    Connections {
        function onRawEvent(event) {
            if (event.name.endsWith("v2"))
                return
            if (event.name === "activelayout") {
                root.handleKeyboardLayoutEvent(event.data)
                return
            }
            if (event.name === "configreloaded")
                root.refreshKeyboardDevices()
            if (event.name.includes("mon"))
                Hyprland.refreshMonitors()
            else if (event.name.includes("workspace") || event.name.includes("window"))
                Hyprland.refreshWorkspaces()
            else
                Hyprland.refreshToplevels()

            updateAll()
            root.stateChanged()
        }

        target: Hyprland
    }
}
