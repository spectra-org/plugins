import QtQuick
import Quickshell
import Spectra

// The configured zones and their current time. Qt's JavaScript has no
// time zone database (no Intl, and toLocaleString ignores timeZone), so
// `date` tells each zone's UTC offset; the times are computed here from
// the offsets. They are asked again every hour, which follows a daylight
// saving change within the hour.
QtObject {
    id: root

    property var plugin
    readonly property var defaults: [
        {
            label: "Tokyo",
            short: "TYO",
            tz: "Asia/Tokyo"
        },
        {
            label: "New York",
            short: "NYC",
            tz: "America/New_York"
        },
        {
            label: "London",
            short: "LON",
            tz: "Europe/London"
        }
    ]
    readonly property var configured: plugin?.settings?.zones ?? defaults ?? []

    // tz -> minutes east of UTC; a zone `date` doesn't know is missing.
    property var offsets: ({})

    // [{label, short, hours, minutes, time, day}] for every zone with a known offset;
    // day: "tomorrow", "yesterday" or "" against the local date.
    readonly property var zones: configured.filter(z => z.tz in offsets).map(z => describe(z, now))

    // The shell's clock (a Spectra without `now` has none: then our own).
    readonly property var now: Spectra.now ?? clock.date
    readonly property SystemClock clock: SystemClock {
        precision: SystemClock.Minutes
    }
    property int hour: now.getHours()
    onHourChanged: refresh()

    onConfiguredChanged: refresh()

    // Asks `date` for every zone in one run. The zone names are passed as
    // arguments, never pasted into the script.
    function refresh(): void {
        const tzs = configured.map(z => z.tz);
        if (!plugin || tzs.length === 0)
            return;
        const script = 'for tz; do ' + 'if [ -e "${TZDIR:-/usr/share/zoneinfo}/$tz" ]; then TZ=$tz date +%z; else echo unknown; fi; ' + 'done';
        // The slot may be gone by the time `date` answers.
        plugin.run(["sh", "-c", script, "sh"].concat(tzs), (code, lines, error) => root?.apply(tzs, code, lines, error));
    }

    function apply(tzs: var, code: int, lines: var, error: var): void {
        if (code !== 0) {
            plugin.log("date failed: " + error);
            return;
        }
        const found = {};
        tzs.forEach((tz, i) => {
            const minutes = parseOffset(lines[i] ?? "");
            if (minutes === null)
                plugin.log("unknown time zone: " + tz);
            else
                found[tz] = minutes;
        });
        offsets = found;
    }

    // "+0530" -> 330; anything else -> null.
    function parseOffset(text: string): var {
        const m = /^([+-])(\d\d)(\d\d)$/.exec(text.trim());
        if (!m)
            return null;
        const minutes = Number(m[2]) * 60 + Number(m[3]);
        return m[1] === "-" ? -minutes : minutes;
    }

    function describe(zone: var, now: var): var {
        // The zone's wall clock, read through the UTC getters.
        const there = new Date(now.getTime() + offsets[zone.tz] * 60000);
        const here = new Date(now.getTime() - now.getTimezoneOffset() * 60000);
        const days = Math.round((Date.UTC(there.getUTCFullYear(), there.getUTCMonth(), there.getUTCDate()) - Date.UTC(here.getUTCFullYear(), here.getUTCMonth(), here.getUTCDate())) / 86400000);
        return {
            label: zone.label ?? zone.tz,
            short: zone.short ?? (zone.label ?? zone.tz).slice(0, 3).toUpperCase(),
            hours: pad(there.getUTCHours()),
            minutes: pad(there.getUTCMinutes()),
            time: pad(there.getUTCHours()) + ":" + pad(there.getUTCMinutes()),
            day: days > 0 ? "tomorrow" : days < 0 ? "yesterday" : ""
        };
    }

    function pad(n: int): string {
        return String(n).padStart(2, "0");
    }
}
