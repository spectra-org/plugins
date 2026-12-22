import QtQuick
import Spectra
import "bytes.js" as Size

// The window (api 1.2; Spectra draws its frame and header): every disk on
// the left, the chosen one's largest folders on the right. The folders
// come from the program on demand: choosing a disk (or opening the window)
// sends `{"du": "<mount>"}`, the program runs `du -x -d1` once and sends
// them in its data.
Item {
    id: root

    property var plugin
    readonly property var look: Spectra.look
    readonly property var mounts: plugin?.data?.mounts ?? []
    readonly property var folders: plugin?.data?.folders ?? null
    property string chosen: "/"
    property bool asked: false

    function ask(path: string): void {
        chosen = path;
        asked = true;
        plugin.send({
            du: path
        });
    }
    Component.onCompleted: ask(chosen)

    readonly property bool fresh: folders !== null && folders.path === chosen
    readonly property real biggest: fresh && folders.rows.length > 0 ? folders.rows[0].size : 1

    Column {
        id: disks
        x: root.look.space.xl
        width: Math.min(25 * root.look.space.lg, (root.width - 3 * root.look.space.xl) / 2)
        spacing: root.look.space.md

        Text {
            text: "Disks"
            color: Spectra.theme.onSurface
            font.pixelSize: root.look.type.title.size
            font.weight: root.look.type.title.weight
            font.family: root.look.fontFamily
        }
        Repeater {
            model: root.mounts
            Disk {
                required property var modelData
                width: disks.width
                mount: modelData
                onPicked: root.ask(modelData.path)
            }
        }
    }

    Column {
        id: largest
        anchors.left: disks.right
        anchors.leftMargin: root.look.space.xl
        anchors.right: parent.right
        anchors.rightMargin: root.look.space.xl
        spacing: root.look.space.sm

        Text {
            text: "Largest folders on " + root.chosen
            color: Spectra.theme.onSurface
            font.pixelSize: root.look.type.title.size
            font.weight: root.look.type.title.weight
            font.family: root.look.fontFamily
        }
        Text {
            visible: !root.fresh
            text: "Measuring (du -x -d1)…"
            color: Spectra.theme.onSurfaceVariant
            font.pixelSize: root.look.type.body.size
            font.family: root.look.fontFamily
        }
        Repeater {
            model: root.fresh ? root.folders.rows : []
            Item {
                id: row
                required property var modelData
                width: largest.width
                height: root.look.control.md

                Text {
                    id: name
                    width: parent.width * 0.45
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideMiddle
                    text: row.modelData.path
                    color: Spectra.theme.onSurface
                    font.pixelSize: root.look.type.body.size
                    font.family: root.look.fontFamily
                }
                Rectangle {
                    anchors.left: name.right
                    anchors.leftMargin: root.look.space.md
                    anchors.right: size.left
                    anchors.rightMargin: root.look.space.md
                    anchors.verticalCenter: parent.verticalCenter
                    height: root.look.space.xs
                    radius: height / 2
                    color: Spectra.theme.surfaceContainerHighest
                    Rectangle {
                        width: parent.width * row.modelData.size / root.biggest
                        height: parent.height
                        radius: height / 2
                        color: Spectra.theme.primary
                    }
                }
                Text {
                    id: size
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6 * root.look.space.md
                    horizontalAlignment: Text.AlignRight
                    text: Size.bytes(row.modelData.size)
                    color: Spectra.theme.onSurfaceVariant
                    font.pixelSize: root.look.type.caption.size
                    font.family: root.look.fontFamily
                }
            }
        }
        Text {
            visible: root.fresh
            text: "Read at " + Qt.formatTime(new Date(root.folders?.at * 1000), "hh:mm") + " · choose a disk to measure it"
            color: Spectra.theme.outline
            font.pixelSize: root.look.type.caption.size
            font.family: root.look.fontFamily
        }
    }
}
