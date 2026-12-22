import QtQuick
import Spectra

// One disk in the popout: the mount and "used of total" over a bar that
// fills as it fills; `picked` on a click.
Item {
    id: root

    property var mount: ({})
    readonly property var look: Spectra.look
    readonly property real share: mount.total ? mount.used / mount.total : 0

    signal picked

    implicitHeight: column.implicitHeight + 2 * look.space.xs

    // The hover plate, as the shell's own rows.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -root.look.space.xs
        radius: root.look.radiusSmall
        color: Spectra.theme.onSurface
        opacity: area.containsMouse ? root.look.stateLayer.hover : 0
    }

    Column {
        id: column
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        spacing: root.look.space.xs

        Item {
            width: parent.width
            implicitHeight: path.implicitHeight

            Text {
                id: path
                width: parent.width - size.implicitWidth - root.look.space.md
                elide: Text.ElideMiddle
                text: root.mount.path ?? ""
                color: Spectra.theme.onSurface
                font.pixelSize: root.look.type.body.size
                font.family: root.look.fontFamily
            }
            Text {
                id: size
                anchors.right: parent.right
                text: bytes(root.mount.used) + " of " + bytes(root.mount.total)
                color: Spectra.theme.onSurfaceVariant
                font.pixelSize: root.look.type.caption.size
                font.family: root.look.fontFamily
            }
        }
        Rectangle {
            width: parent.width
            height: root.look.space.xs
            radius: height / 2
            color: Spectra.theme.surfaceContainerHighest

            Rectangle {
                width: parent.width * Math.min(root.share, 1)
                height: parent.height
                radius: height / 2
                color: root.share >= 0.9 ? Spectra.theme.error : Spectra.theme.primary
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.picked()
    }

    // 1536000000 -> "1.4 GB" (powers of 1024, as df -h).
    function bytes(n: real): string {
        const units = ["B", "KB", "MB", "GB", "TB", "PB"];
        let i = 0;
        while (n >= 1024 && i < units.length - 1) {
            n /= 1024;
            i++;
        }
        return (i > 0 && n < 10 ? n.toFixed(1) : Math.round(n)) + " " + units[i];
    }
}
