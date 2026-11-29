import QtQuick
import QtQuick.Effects
import Quickshell

Rectangle {
    id: root

    property url wallpaperSource: "file://" + Quickshell.env("HOME") + "/wallpaper.jpg"

    clip: true
    color: "black"

    Image {
        id: wallpaper

        anchors.fill: parent
        // Crop the blur's outer edges so they never fade into the fallback.
        anchors.margins: -64
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        layer.enabled: visible
        source: root.wallpaperSource
        sourceSize.height: Math.ceil(height)
        sourceSize.width: Math.ceil(width)
        visible: status === Image.Ready

        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            blur: 1
            blurEnabled: true
            blurMax: 64
        }
    }
    Rectangle {
        anchors.fill: parent
        color: "#60000000"
        visible: wallpaper.status === Image.Ready
    }
}
