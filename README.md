# Spectra plugins

Four small example plugins for [Spectra](https://github.com/spectra-org/shell), written to be read and copied.

- [`git-repos`](git-repos): which git repos under a folder have uncommitted or unpushed work. A Python program.
- [`vpn-switch`](vpn-switch): a dummy VPN menu that shows a long-running program. It connects nothing.
- [`world-clock`](world-clock): other time zones in the bar, a popout and a desktop widget. QML only.
- [`disk-usage`](disk-usage): how full your disks are, and the largest folders. A program and QML.

Each folder is a whole plugin: `plugin.toml`, a README, an `example.toml` that places it, and a Nix package. How to write one: [the plugin guide](https://github.com/spectra-org/shell/blob/master/docs/plugins/README.md). With pictures: [the docs site](https://spectra-org.github.io/configure/plugins/).

## Try them

```sh
systemctl --user stop spectra.service   # one shell owns the bar
tools/try                               # all four, on a temporary copy of your config
tools/try --only world-clock --watch
systemctl --user start spectra.service
```

`tools/try` expects the shell checkout at `../shell` (`--shell <dir>` for another). `nix develop` writes `.qmlls.ini`, so your editor finds `import Spectra`.

## Use one

```nix
# flake.nix
inputs.spectra-plugins.url = "github:spectra-org/plugins";

# home-manager
programs.spectra.plugins.world-clock.package = inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.world-clock;
programs.spectra.shell.settings.bar.entries = [ "workspaces" "spacer" "plugin:world-clock" "clock" ];
```

Without Nix: clone this repo and add the folder's `example.toml` to your `config.toml`, with `@src@` replaced by the folder's path.

## License

GPL-3.0-only.
