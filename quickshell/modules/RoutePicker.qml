pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.services
import qs.theme

PanelWindow {
    id: popup

    property var routes: []
    property string error: ""
    property int session: 0
    readonly property var filteredRoutes: {
        const query = search.text.trim().toLocaleLowerCase()
        return routes.filter(route => route.name.toLocaleLowerCase().includes(query))
    }

    function run(action, id) {
        if (routeCommand.running)
            return
        error = ""
        routeCommand.session = session
        routeCommand.action = action
        // Let the picker report a missing executable through the exit handler.
        routeCommand.command = ["sh", "-c", 'exec thronectl "$@"', "thronectl", "--key-file", Quickshell.env("HOME") + "/.throne_api_key", "--json", action]
        if (action === "route")
            routeCommand.command = routeCommand.command.concat(String(id))
        routeCommand.running = true
    }

    function handleKey(event) {
        if (event.key === Qt.Key_Escape) {
            Panels.routesOpen = false
        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Up || event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
            const direction = event.key === Qt.Key_Down || event.key === Qt.Key_PageDown ? 1 : -1
            const step = event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp ? 5 : 1
            if (routeList.count) {
                routeList.currentIndex = Math.max(0, Math.min(routeList.count - 1, routeList.currentIndex + direction * step))
                routeList.positionViewAtIndex(routeList.currentIndex, ListView.Contain)
            }
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            const route = filteredRoutes[routeList.currentIndex]
            if (route)
                run("route", route.id)
        } else if (event.key === Qt.Key_R && (event.modifiers & Qt.ControlModifier)) {
            run("routes")
        } else {
            return
        }
        event.accepted = true
    }

    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-routes"
    color: "transparent"
    contentItem.opacity: Theme.windowOpacity
    exclusionMode: ExclusionMode.Ignore
    screen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: Panels.routesOpen

    onVisibleChanged: {
        if (visible) {
            ++session
            routes = []
            error = ""
            search.clear()
            search.forceActiveFocus()
            run("routes")
        }
    }

    anchors {
        bottom: true
        left: true
        right: true
        top: true
    }

    Process {
        id: routeCommand

        property string action
        property int session

        stderr: StdioCollector {
            id: errors
        }
        stdout: StdioCollector {
            id: output
        }

        onExited: (exitCode, exitStatus) => {
            if (!popup.visible)
                return
            if (session !== popup.session) {
                popup.run("routes")
                return
            }
            if (exitCode === 127) {
                popup.error = "thronectl is missing from Quickshell’s PATH"
                return
            }
            if (exitCode !== 0 || exitStatus !== 0) {
                popup.error = errors.text.trim() || "Could not run thronectl (exit " + exitCode + ")"
                return
            }
            if (action === "route") {
                Panels.routesOpen = false
                return
            }
            try {
                const result = JSON.parse(output.text)
                if (!Array.isArray(result.routes) || result.routes.some(route => !Number.isInteger(route?.id) || typeof route.name !== "string"))
                    throw new Error("Invalid routes")
                popup.routes = result.routes
                const activeIndex = popup.filteredRoutes.findIndex(route => route.active)
                routeList.currentIndex = routeList.count ? Math.max(0, activeIndex) : -1
                if (routeList.currentIndex >= 0)
                    routeList.positionViewAtIndex(routeList.currentIndex, ListView.Contain)
            } catch (_) {
                popup.error = "Throne returned an invalid routing profile list"
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.35)

        MouseArea {
            anchors.fill: parent
            onClicked: Panels.routesOpen = false
        }
    }

    Rectangle {
        anchors.centerIn: parent
        border.color: Theme.outline_variant
        border.width: 1
        color: Theme.surface_container
        height: Math.min(640, popup.height - Theme.paddingLarge * 2)
        radius: Theme.radiusDialog
        width: Math.min(760, popup.width - Theme.paddingLarge * 2)

        MouseArea {
            anchors.fill: parent
            onClicked: search.forceActiveFocus()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.paddingLarge
            spacing: Theme.spacingLarge

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    color: Theme.on_surface
                    font.bold: true
                    font.family: Theme.sans
                    font.pixelSize: Theme.fontTitle
                    text: "Throne routing profiles"
                }
                PickerButton {
                    enabled: !routeCommand.running
                    text: "Refresh"
                    onClicked: popup.run("routes")
                }
                PickerButton {
                    text: "Close"
                    onClicked: Panels.routesOpen = false
                }
            }

            TextField {
                id: search

                Layout.fillWidth: true
                color: Theme.on_surface
                font.family: Theme.sans
                font.pixelSize: Theme.fontMedium
                padding: Theme.spacingLarge
                placeholderText: "Search routing profiles…"
                placeholderTextColor: Theme.on_surface_variant
                selectByMouse: true
                selectedTextColor: Theme.on_primary_container
                selectionColor: Theme.primary_container

                background: Rectangle {
                    border.color: search.activeFocus ? Theme.primary : Theme.outline_variant
                    border.width: 1
                    color: Theme.surface_container_low
                    radius: Theme.radiusNormal
                }

                Keys.onPressed: event => popup.handleKey(event)
                onTextChanged: routeList.currentIndex = popup.filteredRoutes.length ? 0 : -1
            }

            Text {
                Layout.fillWidth: true
                color: Theme.error
                font.family: Theme.sans
                font.pixelSize: Theme.fontBody
                text: popup.error
                textFormat: Text.PlainText
                visible: Boolean(popup.error)
                wrapMode: Text.Wrap
            }

            ListView {
                id: routeList

                Layout.fillHeight: true
                Layout.fillWidth: true
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                currentIndex: -1
                model: popup.filteredRoutes
                spacing: Theme.spacingCompact

                ScrollBar.vertical: ScrollBar {}
                delegate: Rectangle {
                    id: row

                    required property int index
                    required property var modelData

                    border.color: routeList.currentIndex === index ? Theme.primary : "transparent"
                    border.width: 1
                    color: routeList.currentIndex === index ? Theme.secondary_container : Theme.surface_container_low
                    height: 56
                    radius: Theme.radiusNormal
                    width: routeList.width

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Theme.spacingLarge

                        Text {
                            Layout.fillWidth: true
                            color: Theme.on_surface
                            elide: Text.ElideRight
                            font.family: Theme.sans
                            font.pixelSize: Theme.fontMedium
                            text: row.modelData.name
                            textFormat: Text.PlainText
                        }
                        Text {
                            color: Theme.on_surface_variant
                            font.family: Theme.sans
                            font.pixelSize: Theme.fontSmall
                            text: row.modelData.active ? "Active" : "In use"
                            visible: row.modelData.active || row.modelData.in_use
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: !routeCommand.running
                        hoverEnabled: true

                        onClicked: popup.run("route", row.modelData.id)
                        onEntered: routeList.currentIndex = row.index
                    }
                }

                Text {
                    anchors.centerIn: parent
                    color: Theme.on_surface_variant
                    font.family: Theme.sans
                    font.pixelSize: Theme.fontMedium
                    text: routeCommand.running ? "Loading routing profiles…" : (search.text.trim() ? "No matching profiles" : "No routing profiles")
                    visible: routeList.count === 0 && !popup.error
                }
            }

            Text {
                Layout.fillWidth: true
                color: Theme.on_surface_variant
                font.family: Theme.sans
                font.pixelSize: Theme.fontSmall
                text: routeCommand.running && routeCommand.action === "route" ? "Switching routing profile…" : "↑↓ select · Enter activate · Ctrl+R refresh · Esc close"
            }
        }
    }

    component PickerButton: Button {
        id: button

        focusPolicy: Qt.NoFocus
        font.family: Theme.sans
        font.pixelSize: Theme.fontBody
        opacity: enabled ? 1 : Theme.opacityMuted
        padding: Theme.spacingNormal

        background: Rectangle {
            color: button.down ? Theme.primary_container : (button.hovered ? Theme.surface_container_highest : Theme.surface_container_high)
            radius: Theme.radiusCompact
        }
        contentItem: Text {
            color: Theme.on_surface
            font: button.font
            horizontalAlignment: Text.AlignHCenter
            text: button.text
            verticalAlignment: Text.AlignVCenter
        }
    }
}
