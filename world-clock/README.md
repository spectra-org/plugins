# world-clock

A [Spectra](https://github.com/spectra-org/shell) plugin with a look and no program ([how looks work](https://github.com/spectra-org/shell/blob/master/docs/plugins/look.md)): the time in other time zones, in all three slots.

- **Bar:** the first zone in a pill, its short label over the hours and minutes (like the bar's clock). A click opens the popout.
- **Popout:** every zone: its label, its time, and "tomorrow" or "yesterday" when its date is not yours.
- **Widget:** the same list on the desktop, in larger type.

It uses only `Spectra.theme` colours and `Spectra.look` sizes, so it follows your theme and style.

## Files
```
plugin.toml    the name, the api, the three slot files, the zones setting
Zones.qml      the zones and their times (shared by the slots)
ZoneList.qml   the zone table (the popout and the widget)
Bar.qml  Popout.qml  Widget.qml
```

**Time zones:** Qt's JavaScript has no time zone database (no `Intl`; `toLocaleString` ignores `timeZone`). So `Zones.qml` asks `date` for each zone's UTC offset (`TZ=Asia/Tokyo date +%z`, through `plugin.run`, the zone names passed as arguments) and computes the times from the offsets. It asks again every hour, so a daylight saving change shows within the hour. A zone that is not in the zone database (`$TZDIR`, else `/usr/share/zoneinfo`) is left out and named in the plugin's log.

## Settings
`zones` (declared in `plugin.toml` as a list of tables, so Settings › Plugins shows it and `spectra plugin check` refuses a bad one): a list of `{ label, tz, short }`: `tz` an IANA zone name (`Asia/Tokyo`), `label` the name shown, `short` the bar's label (at most 4 characters; default: the label's first three letters, upper case). Default: Tokyo, New York, London. The bar shows the first zone.

## Placing it

`config.toml` (this repo cloned to `~/code/plugins`):
```toml
[bar]
entries = ["workspaces", "spacer", "plugin:world-clock", "clock"]

[plugins.world-clock]
src = "~/code/plugins/world-clock"

[plugins.world-clock.settings]
zones = [
    { label = "Tokyo", short = "TYO", tz = "Asia/Tokyo" },
    { label = "New York", short = "NYC", tz = "America/New_York" },
]

[plugins.world-clock.widget]   # only for the desktop widget
position = "top-right"
```

Nix (home-manager, with this repo (`github:spectra-org/plugins`) as a flake input `spectra-plugins`; the package is the plugin folder, checked at build time):
```nix
programs.spectra.plugins.world-clock = {
    src = inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.world-clock;
    settings.zones = [
        { label = "Tokyo"; short = "TYO"; tz = "Asia/Tokyo"; }
        { label = "New York"; short = "NYC"; tz = "America/New_York"; }
    ];
    widget.position = "top-right";
};
programs.spectra.shell.settings.bar.entries = ["workspaces" "spacer" "plugin:world-clock" "clock"];
```

Check the folder: `spectra plugin check ~/code/plugins/world-clock`; running: `spectra plugin list`, its log in `~/.local/state/spectra/plugins/world-clock.log`. After an edit: `spectra plugin restart world-clock`.

`example.toml` holds the config snippet with `@src@` for this folder: `tools/try` in this repo merges it into a temporary copy of your config.
