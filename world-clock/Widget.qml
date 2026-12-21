import QtQuick
import Spectra

// The desktop widget: every zone, in larger type (the card around it is
// the shell's).
ZoneList {
    id: root

    property var plugin

    Zones {
        id: clock
        plugin: root.plugin
    }

    zones: clock.zones
    labelRole: "title"
    timeRole: "headlineLarge"
}
