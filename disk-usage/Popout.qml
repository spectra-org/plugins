import QtQuick
import Spectra

// Every disk: its mount, how much is used, and a bar. A click on a disk
// asks the program to open it in the file manager.
Column {
    id: root

    property var plugin
    readonly property var look: Spectra.look

    spacing: look.space.md

    Text {
        text: "Disks"
        color: Spectra.theme.onSurface
        font.pixelSize: root.look.type.title.size
        font.weight: root.look.type.title.weight
        font.family: root.look.fontFamily
    }
    Repeater {
        model: root.plugin?.data?.mounts ?? []

        Disk {
            required property var modelData
            width: root.look.fieldWidth
            mount: modelData
            // docs:start (the docs site's excerpt: a message to the program)
            onPicked: root.plugin.send({
                open: modelData.path
            })
            // docs:end
        }
    }
    // The whole picture (the window's largest folders): plugin.openWindow().
    Text {
        visible: root.plugin?.running ?? false
        text: "Largest folders…"
        color: Spectra.theme.primary
        font.pixelSize: root.look.type.body.size
        font.family: root.look.fontFamily
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.plugin.openWindow()
        }
    }
    Text {
        visible: !(root.plugin?.running ?? false)
        text: "Reading the disks…"
        color: Spectra.theme.onSurfaceVariant
        font.pixelSize: root.look.type.body.size
        font.family: root.look.fontFamily
    }
}
