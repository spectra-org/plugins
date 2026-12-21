# Spectra plugins: examples

Three small plugins for [Spectra](https://github.com/spectra-org/shell), one of each kind, written to be read and copied. Each folder is a whole plugin with its README, the config that places it (`example.toml`) and a Nix package.

| Folder | Kind | What it does |
|---|---|---|
| [`git-repos`](git-repos) | [command module](https://github.com/spectra-org/shell/blob/master/docs/plugins/command.md) (Python) | how many git repos under a folder have uncommitted or unpushed work; the popout lists them, a pick opens a terminal there |
| [`world-clock`](world-clock) | [QML plugin](https://github.com/spectra-org/shell/blob/master/docs/plugins/qml.md) | the time in other time zones: in the bar, a popout and a desktop widget |
| [`vpn-switch`](vpn-switch) | [process plugin](https://github.com/spectra-org/shell/blob/master/docs/plugins/process.md) (Python) | **a dummy** VPN switch: a menu of connections, a busy state while "connecting", notifications; it connects nothing |

Which kind to write, and how: [the plugin guides](https://github.com/spectra-org/shell/blob/master/docs/plugins/README.md). The same examples, with pictures: [the docs site](https://spectra-org.github.io/configure/plugins/).

## Try them

`tools/try` runs Spectra from a shell checkout with all three placed in the bar, on a temporary copy of your config (your `config.toml` is only read). Stop your own Spectra first: one shell owns the bar and the daemon socket.
```sh
systemctl --user stop spectra.service
tools/try                     # all three; Ctrl-C ends it
tools/try --only world-clock  # one of them
tools/try --watch             # QML reloads, a changed folder restarts its plugin
systemctl --user start spectra.service
```
It looks for the shell checkout beside this repo (`../shell`, `--shell <dir>` for another); `tools/try --help` lists the rest.

## Use one

**config.toml:** clone this repo (say to `~/code/plugins`) and add the folder's `example.toml` to your config, `@src@` replaced by the folder (`~/code/plugins/world-clock`). Each folder's README shows the snippet.

**Nix (home-manager):** add this repo as a flake input and take the plugin's package:
```nix
# flake.nix
inputs.spectra-plugins.url = "github:spectra-org/plugins";

# home.nix
programs.spectra.plugins.world-clock.src = inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.world-clock;
programs.spectra.shell.settings.bar.entries = ["workspaces" "spacer" "plugin:world-clock" "clock"];
```
The packages: `git-repos` (the script with its Python and git), `world-clock` (the plugin folder) and `vpn-switch` (the program with its Python). The flake's `lib.examples` lists each example's kind and files; the docs site is generated from it.

## Licence

GPL-3.0-only (`LICENSE`), like Spectra.
