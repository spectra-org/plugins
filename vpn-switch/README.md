# vpn-switch

**A dummy.** A [Spectra](https://github.com/spectra-org/shell) plugin with a program kept running ([how programs work](https://github.com/spectra-org/shell/blob/master/docs/plugins/program.md), [the protocol](https://github.com/spectra-org/shell/blob/master/docs/plugins/protocol.md)) that switches between VPN connections without connecting anything: the connections are names from its settings, and "connecting" is a short wait. It shows that a plugin can do what a real VPN switch needs; to make it real, replace the wait in `Switch.connect` (and `disconnect`) with your VPN tool (`nmcli connection up`, `wg-quick up`, `mullvad connect`).

The bar shows the active connection, or "off". A click opens the popout: one row per connection, the active one checked, and "Disconnect". Picking a connection shows it as connecting (the entry spins), then connected. The state lives in the program's memory: a restart starts disconnected.

In the launcher (`>con`): a "Connect <name>" command per connection, which the program announces (a `commands` message; picking one comes back as `command {id}`), the active one marked; "Disconnect VPN" is fixed in `plugin.toml` (`send = { disconnect = true }`). Each is a keybind too: `spectra:plugin:vpn-switch:connect-home`.

`plugin.toml` and one Python file, `vpn-switch`, standard library only; the small `Spectra` class in it is the protocol side (send a message, read Spectra's).

Settings (declared in `plugin.toml`): `connections` (the names, default `["Home", "Work", "Mullvad SE"]`), `connect_seconds` (the fake wait, 0 to 10, default 1).

## Placing it

`config.toml` (this repo cloned to `~/code/plugins`; it needs a `python3` on PATH):
```toml
[bar]
entries = ["workspaces", "spacer", "plugin:vpn-switch", "clock"]

[plugins.vpn-switch]
src = "~/code/plugins/vpn-switch"
settings = { connections = ["Home", "Work", "Mullvad SE"] }
```

Nix (home-manager, with this repo (`github:spectra-org/plugins`) as a flake input `spectra-plugins`; the package is the plugin's folder and brings its Python):
```nix
programs.spectra.plugins.vpn-switch = {
    package = inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.vpn-switch;
    settings.connections = ["Home" "Work" "Mullvad SE"];
};
programs.spectra.shell.settings.bar.entries = ["workspaces" "spacer" "plugin:vpn-switch" "clock"];
```

Check the folder: `spectra plugin check ~/code/plugins/vpn-switch`; running: `spectra plugin list`, its log in `~/.local/state/spectra/plugins/vpn-switch.log`.

`example.toml` holds the config snippet with `@src@` for this folder: `tools/try` in this repo merges it into a temporary copy of your config.
