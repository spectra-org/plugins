import QtQuick
import QtQuick.Layouts
import Spectra

// The zones as a table: label, time, and "tomorrow" or "yesterday" when
// the zone's date is not today's. `labelRole` and `timeRole` pick the
// type sizes from the scale (the widget uses larger ones than the popout).
GridLayout {
    id: root

    property var zones: []
    property string labelRole: "body"
    property string timeRole: "title"
    readonly property var look: Spectra.look

    columns: 3
    columnSpacing: look.space.lg
    rowSpacing: look.space.xs

    Repeater {
        // Three cells per zone, in reading order.
        model: root.zones.reduce((cells, z) => cells.concat([
                {
                    text: z.label,
                    role: root.labelRole,
                    color: Spectra.theme.onSurfaceVariant
                },
                {
                    text: z.time,
                    role: root.timeRole,
                    color: Spectra.theme.onSurface
                },
                {
                    text: z.day,
                    role: "caption",
                    color: Spectra.theme.outline
                }
            ]), [])

        Text {
            required property var modelData
            Layout.alignment: Qt.AlignVCenter
            text: modelData.text
            color: modelData.color
            font.pixelSize: root.look.type[modelData.role].size
            font.weight: root.look.type[modelData.role].weight
            font.family: root.look.fontFamily
        }
    }
}
