import QtQuick
import Spectra

// The popout: a title and every configured zone.
Column {
    id: root

    property var plugin
    readonly property var look: Spectra.look

    Zones {
        id: clock
        plugin: root.plugin
    }

    spacing: look.space.md

    Text {
        text: "World clock"
        color: Spectra.theme.onSurface
        font.pixelSize: root.look.type.title.size
        font.weight: root.look.type.title.weight
        font.family: root.look.fontFamily
    }
    ZoneList {
        zones: clock.zones
    }
    Text {
        visible: clock.zones.length === 0
        text: "No known time zone (see the plugin's log)"
        color: Spectra.theme.onSurfaceVariant
        font.pixelSize: root.look.type.body.size
        font.family: root.look.fontFamily
    }
}
