# Spectra plugins: examples

Four small plugins for [Spectra](https://github.com/spectra-org/shell), written to be read and copied. A plugin has a program that gives the data, a look (QML) that draws it, or both; here is each combination. Each declares its settings (`[settings.<key>]`, shown in Settings › Plugins) and most add launcher commands (`[[commands]]`). Each folder is a whole plugin with its `plugin.toml`, README, the config that places it (`example.toml`) and a Nix package.

| Folder | Has | What it does |
|---|---|---|
| [`git-repos`](git-repos) | a [program](https://github.com/spectra-org/shell/blob/master/docs/plugins/program.md) (Python, run every 30 s) | how many git repos under a folder have uncommitted or unpushed work; the popout lists them, a pick opens a terminal there; a launcher pick list (`>dirty`) |
| [`vpn-switch`](vpn-switch) | a [program](https://github.com/spectra-org/shell/blob/master/docs/plugins/program.md) (Python, kept running) | **a dummy** VPN switch: a menu of connections, a busy state while "connecting", a launcher command per connection (announced by the program); it connects nothing |
| [`world-clock`](world-clock) | a [look](https://github.com/spectra-org/shell/blob/master/docs/plugins/look.md) | the time in other time zones: in the bar, a popout and a desktop widget; its zones a declared setting (a list of tables) |
| [`disk-usage`](disk-usage) | a program and a look | how full your disks are: a ring in the bar, a bar per disk in the popout, a window with the largest folders (`du` on demand) opened from the launcher |

How to write one: [the plugin guide](https://github.com/spectra-org/shell/blob/master/docs/plugins/README.md). The same examples, with pictures: [the docs site](https://spectra-org.github.io/configure/plugins/).

## Try them

`tools/try` runs Spectra from a shell checkout with all four placed in the bar, on a temporary copy of your config (your `config.toml` is only read). Stop your own Spectra first: one shell owns the bar and the daemon socket.
```sh
systemctl --user stop spectra.service
tools/try                     # all four; Ctrl-C ends it
tools/try --only world-clock  # one of them
tools/try --watch             # QML reloads, a changed folder restarts its plugin
systemctl --user start spectra.service
```
It looks for the shell checkout beside this repo (`../shell`, `--shell <dir>` for another); `tools/try --help` lists the rest.

**Editor:** `nix develop` (or direnv) writes `.qmlls.ini`, so qmlls finds Qt, Quickshell and `import Spectra` (from the shell checkout beside this one, or `$SPECTRA_TRY_SHELL`).

## Use one

**config.toml:** clone this repo (say to `~/code/plugins`) and add the folder's `example.toml` to your config, `@src@` replaced by the folder (`~/code/plugins/world-clock`). Each folder's README shows the snippet.

**Nix (home-manager):** add this repo as a flake input and take the plugin's package:
```nix
# flake.nix
inputs.spectra-plugins.url = "github:spectra-org/plugins";

# home.nix
programs.spectra.plugins.world-clock.package = inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.world-clock;
programs.spectra.shell.settings.bar.entries = ["workspaces" "spacer" "plugin:world-clock" "clock"];
```
Each package is the plugin's folder, its program's Python and tools included. The flake's `lib.examples` lists each example's parts and files; the docs site is generated from it.

## Licence

GPL-3.0-only (`LICENSE`), like Spectra.
