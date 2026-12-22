// docs:start (the docs site's excerpt: a slot)
import QtQuick
import Spectra

// The first zone in a pill: its short label over the hours and minutes,
// in the bar clock's type. A click opens the popout with every zone.
Item {
    id: root

    property var plugin
    readonly property var look: Spectra.look
    readonly property var zone: clock.zones[0] ?? null

    Zones {
        id: clock
        plugin: root.plugin
    }

    implicitWidth: look.barPillWidth
    implicitHeight: column.implicitHeight + 2 * look.space.sm
    // docs:end

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Spectra.theme.surfaceContainerHigh
    }

    Column {
        id: column
        anchors.centerIn: parent

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.zone?.short ?? "--"
            color: Spectra.theme.primary
            font.pixelSize: root.look.type.caption.size
            font.weight: root.look.type.label.weight
            font.family: root.look.fontFamily
        }
        Repeater {
            model: root.zone ? [root.zone.hours, root.zone.minutes] : []

            Text {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                text: modelData
                color: Spectra.theme.onSurface
                font.pixelSize: root.look.type[root.look.barClockRole].size
                font.weight: root.look.type[root.look.barClockRole].weight
                font.family: root.look.fontFamily
            }
        }
    }

    // docs:start
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.plugin?.openPopout()
    }
}
// docs:end
