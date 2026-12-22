import QtQuick
import Spectra

// The fullest disk as a ring in a pill, its percent under it (the bar's
// own audio ring's size); a click opens the popout with every disk.
Item {
    id: root

    property var plugin
    readonly property var look: Spectra.look
    readonly property var mounts: plugin?.data?.mounts ?? []
    // docs:start (the docs site's excerpt: the look reads its program's data)
    readonly property real fullest: Math.max(0, ...mounts.map(m => m.used / m.total))
    readonly property color tone: fullest >= 0.9 ? Spectra.theme.error : Spectra.theme.primary
    // docs:end

    implicitWidth: look.barPillWidth
    implicitHeight: column.implicitHeight + 2 * look.space.sm

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Spectra.theme.surfaceContainerHigh
    }

    Column {
        id: column
        anchors.centerIn: parent
        spacing: root.look.space.xs

        Ring {
            anchors.horizontalCenter: parent.horizontalCenter
            size: root.look.barAudioRingSize
            thickness: root.look.barAudioRingThickness
            value: root.fullest
            color: root.tone
            track: Spectra.theme.outlineVariant
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.mounts.length ? Math.round(100 * root.fullest) : "…"
            color: Spectra.theme.onSurface
            font.pixelSize: root.look.type.caption.size
            font.weight: root.look.type.label.weight
            font.family: root.look.fontFamily
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.plugin?.openPopout()
    }
}
