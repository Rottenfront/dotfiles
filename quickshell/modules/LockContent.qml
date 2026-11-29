pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services as Services
import qs.theme

FocusScope {
    id: root

    required property var controller

    focus: true

    Component.onCompleted: password.forceActiveFocus()

    LockBackground {
        anchors.fill: parent
    }
    Connections {
        function onClearInputs() {
            password.clear()
            password.forceActiveFocus()
        }

        target: root.controller
    }
    Connections {
        function onBusyChanged() {
            if (!root.controller.busy)
                password.forceActiveFocus()
        }

        target: root.controller
    }
    Rectangle {
        id: card

        anchors.centerIn: parent
        border.color: Theme.outline_variant
        border.width: 1
        color: Theme.surface_container
        height: content.implicitHeight + Theme.paddingLarge * 2
        radius: Theme.radiusDialog
        // Keep the entire card usable on smaller outputs.
        scale: Math.min(1, Math.max(0, root.height - Theme.paddingLarge * 2) / height)
        width: Math.min(400, Math.max(0, parent.width - Theme.paddingLarge * 2))

        ColumnLayout {
            id: content

            anchors.fill: parent
            anchors.margins: Theme.paddingLarge
            spacing: Theme.spacingSection

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                color: Theme.primary_container
                implicitHeight: 56
                implicitWidth: 56
                radius: Theme.radiusCard

                Text {
                    anchors.centerIn: parent
                    color: Theme.primary
                    font.family: Theme.icons
                    font.pixelSize: Theme.fontDisplay
                    text: "󰌾"
                }
            }
            Text {
                Layout.fillWidth: true
                color: Theme.on_surface
                elide: Text.ElideRight
                font.family: Theme.mono
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                text: root.controller.userName
                textFormat: Text.PlainText
            }
            Rectangle {
                Layout.fillWidth: true
                color: Theme.surface_container_high
                implicitHeight: mediaRow.implicitHeight + Theme.spacingLarge * 2
                radius: Theme.radiusCard

                RowLayout {
                    id: mediaRow

                    anchors.fill: parent
                    anchors.margins: Theme.spacingLarge
                    spacing: Theme.spacingLarge

                    Rectangle {
                        clip: true
                        color: Theme.secondary_container
                        implicitHeight: 48
                        implicitWidth: 48
                        radius: Theme.radiusLarge

                        Image {
                            id: artwork

                            anchors.fill: parent
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                            source: Services.Media.artUrl
                            sourceSize.height: 96
                            sourceSize.width: 96
                            visible: status === Image.Ready
                        }
                        Text {
                            anchors.centerIn: parent
                            color: Theme.secondary
                            font.family: Theme.icons
                            font.pixelSize: Theme.fontIconLarge
                            text: "󰝚"
                            visible: artwork.status !== Image.Ready
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingSmall

                        Text {
                            Layout.fillWidth: true
                            color: Theme.on_surface
                            elide: Text.ElideRight
                            font.family: Theme.sans
                            font.pixelSize: Theme.fontMedium
                            font.weight: Font.DemiBold
                            text: Services.Media.active ? Services.Media.title : "Nothing playing"
                            textFormat: Text.PlainText
                        }
                        Text {
                            Layout.fillWidth: true
                            color: Theme.on_surface_variant
                            elide: Text.ElideRight
                            font.family: Theme.sans
                            font.pixelSize: Theme.fontSmall
                            text: Services.Media.active ? Services.Media.artist || Services.Media.currentPlayerName : "Media will appear here"
                            textFormat: Text.PlainText
                        }
                    }
                    LockButton {
                        Accessible.name: Services.Media.isPlaying ? "Pause media" : "Play media"
                        enabled: Services.Media.activePlayer?.canTogglePlaying ?? false
                        iconOnly: true
                        implicitWidth: Theme.buttonHeight
                        text: Services.Media.isPlaying ? "󰏤" : "󰐊"

                        onClicked: Services.Media.playPause()
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingNormal

                TextField {
                    id: password

                    Accessible.name: "Unlock password"
                    Layout.fillWidth: true
                    color: Theme.on_surface
                    echoMode: root.controller.responseVisible ? TextInput.Normal : TextInput.Password
                    enabled: !root.controller.busy
                    font.family: Theme.mono
                    font.pixelSize: Theme.fontMedium
                    implicitHeight: Theme.buttonHeightLarge
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                    leftPadding: Theme.spacingWide
                    placeholderText: root.controller.busy ? "Authenticating…" : root.controller.prompt
                    placeholderTextColor: Theme.on_surface_variant
                    rightPadding: Theme.spacingWide
                    selectByMouse: true

                    background: Rectangle {
                        border.color: password.activeFocus ? Theme.primary : Theme.outline_variant
                        border.width: 1
                        color: Theme.surface_container_low
                        radius: Theme.radiusPill
                    }

                    Keys.onEscapePressed: clear()
                    onAccepted: root.controller.submit(text)
                }
                LockButton {
                    Accessible.name: "Unlock session"
                    accent: true
                    enabled: !root.controller.busy && password.length > 0
                    iconOnly: true
                    implicitHeight: Theme.buttonHeightLarge
                    implicitWidth: Theme.buttonHeightLarge
                    text: "󰌾"

                    onClicked: root.controller.submit(password.text)
                }
            }
            Text {
                Layout.fillWidth: true
                color: Theme.error
                font.family: Theme.sans
                font.pixelSize: Theme.fontSmall
                horizontalAlignment: Text.AlignHCenter
                text: root.controller.feedback
                textFormat: Text.PlainText
                visible: text.length > 0
                wrapMode: Text.Wrap
            }
            Rectangle {
                Layout.fillWidth: true
                color: Theme.outline_variant
                implicitHeight: 1
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingNormal

                LockButton {
                    Layout.fillWidth: true
                    text: "Sleep"

                    onClicked: root.controller.power("suspend")
                }
                LockButton {
                    Layout.fillWidth: true
                    text: "Reboot"

                    onClicked: root.controller.power("reboot")
                }
                LockButton {
                    Layout.fillWidth: true
                    destructive: true
                    text: "Shut down"

                    onClicked: root.controller.power("poweroff")
                }
            }
        }
    }

    component LockButton: Button {
        id: button

        property bool accent: false
        property bool destructive: false
        property bool iconOnly: false

        implicitHeight: Theme.buttonHeight
        implicitWidth: 96
        opacity: enabled ? 1 : Theme.opacityMuted

        background: Rectangle {
            border.color: button.activeFocus ? Theme.primary : Theme.outline_variant
            border.width: 1
            color: button.down ? Theme.primary_container : button.hovered ? Theme.surface_container_highest : button.accent ? Theme.primary_container : Theme.surface_container_high
            radius: Theme.radiusPill

            Behavior on color {
                ColorAnimation {
                    duration: Theme.durationHover
                }
            }
        }
        contentItem: Text {
            color: button.destructive ? Theme.error : button.accent ? Theme.primary : Theme.on_surface
            font.family: button.iconOnly ? Theme.icons : Theme.sans
            font.pixelSize: button.iconOnly ? Theme.fontIconLarge : Theme.fontBody
            horizontalAlignment: Text.AlignHCenter
            text: button.text
            verticalAlignment: Text.AlignVCenter
        }
    }
}
