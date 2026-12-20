import QtQuick
import Quickshell
import qs.theme

PanelWindow {
    id: root

    required property bool barVisible
    readonly property ControlCenter controlCenter: controlCenterLoader.item as ControlCenter

    color: "transparent"
    contentItem.opacity: Theme.windowOpacity
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    implicitHeight: screen?.height ?? 0
    implicitWidth: screen?.width ?? 0

    function toggleControlCenter(): void {
        controlCenterLoader.active = true
        if (controlCenter)
            controlCenter.opened = !controlCenter.opened
    }

    mask: Region {
        Region {
            height: topBar.height + Math.min(0, topBar.y)
            width: topBar.width
            x: topBar.x
            y: Math.max(0, topBar.y)
        }
        Region {
            item: root.controlCenter?.visible ? root.controlCenter : null
        }
    }

    anchors {
        bottom: true
        left: true
        right: true
        top: true
    }
    PanelWindow {
        color: "transparent"
        contentItem.opacity: Theme.windowOpacity
        focusable: false
        implicitHeight: root.barVisible ? topBar.height : 0
        implicitWidth: 0
        mask: root.mask
        screen: root.screen

        anchors {
            top: true
        }
    }
    TopBar {
        id: topBar

        y: root.barVisible ? 0 : -height

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.durationFade
                easing.type: Easing.InOutQuad
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: Theme.durationFade
                easing.type: Easing.OutCubic
            }
        }
    }
    Loader {
        id: controlCenterLoader

        active: false
        anchors.fill: parent
        focus: true

        sourceComponent: ControlCenter {}
    }
}
