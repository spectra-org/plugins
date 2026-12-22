# disk-usage

A [Spectra](https://github.com/spectra-org/shell) plugin with both parts ([the program](https://github.com/spectra-org/shell/blob/master/docs/plugins/program.md), [the look](https://github.com/spectra-org/shell/blob/master/docs/plugins/look.md)): how full your disks are.

- **The program** (`disk-usage`, Python, standard library and `df`; mode `running`): every `interval` seconds it reads the local disks (`df`, leaving out kernel and memory filesystems and the same disk seen twice) and sends them as the value's `data` (`{"mounts": [{"path", "used", "total"}]}`), with the fullest one's percent as the text. A message `{"open": "<mount>"}` from the look opens that mount in your file manager (`xdg-open`); `{"du": "<mount>"}` runs `du -x -d1` on it once (on its own thread) and adds its largest folders to the data (`folders`).
- **The look** (QML): `Bar.qml` draws the fullest disk as a ring (red from 90 %) over its percent; `Popout.qml` lists every disk with "used of total" and a bar; a click on one sends the program `{"open": path}` (`plugin.send`), "Largest folders…" opens the window. `Window.qml` (the window, `[window]` in `plugin.toml`; Spectra draws its frame): every disk, and the chosen one's largest folders, asked for when it opens or a disk is chosen.
- **The command** "Open disk usage" (`[[commands]]`, `open = "window"`): `>disk` in the launcher, or a keybind: `hl.bind("SUPER + D", hl.dsp.global("spectra:plugin:disk-usage:open"))`.

It uses only `Spectra.theme` colours and `Spectra.look` sizes, so it follows your theme and style.

Settings (declared in `plugin.toml`, shown in Settings › Plugins): `interval` (seconds between reads, 5 to 3600, default 60).

## Placing it

`config.toml` (this repo cloned to `~/code/plugins`; it needs a `python3` on PATH):
```toml
[bar]
entries = ["workspaces", "spacer", "plugin:disk-usage", "clock"]

[plugins.disk-usage]
src = "~/code/plugins/disk-usage"
```

Nix (home-manager, with this repo (`github:spectra-org/plugins`) as a flake input `spectra-plugins`; the package is the plugin's folder and brings its Python, `df` and `xdg-open`):
```nix
programs.spectra.plugins.disk-usage.package = inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.disk-usage;
programs.spectra.shell.settings.bar.entries = ["workspaces" "spacer" "plugin:disk-usage" "clock"];
```

Running: `spectra plugin list`; its log (the opened mounts, a Python traceback) in `~/.local/state/spectra/plugins/disk-usage.log`. Try it by hand: `./disk-usage`, then type `{"type":"welcome","settings":{}}`.

`example.toml` holds the config snippet with `@src@` for this folder: `tools/try` in this repo merges it into a temporary copy of your config.
