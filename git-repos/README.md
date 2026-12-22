# git-repos

A [Spectra](https://github.com/spectra-org/shell) plugin with a program ([how programs work]({G}program.md)), run every 30 seconds: how many git repos under a folder have uncommitted changes or unpushed commits. Hover or click the entry: the popout lists them with what is open ("3 changed · 2 ahead"); pick one to open a terminal in it.

It only reads: `git status` per repo (without taking git's index lock), never a fetch, so "ahead" is against what your clone last saw of its upstream. It searches `--depth` levels down (default 3), skips hidden folders (`.worktrees`, `.cache`), `node_modules`, `target`, `result`, `venv`, and does not look inside a repo for more repos. The popout shows at most 50.

`plugin.toml` and one Python file, `git-repos`, with three commands:
```
git-repos [--root DIR] [--depth N] [--terminal PROGRAM] status   # the bar's line
git-repos [--root DIR] [--depth N] [--terminal PROGRAM] menu     # the popout's rows
git-repos [--terminal PROGRAM] open DIR                          # what a picked row runs
```
In the launcher, "Open dirty repo…" (`>dirty`, `rows = true` in `plugin.toml`) lists the same rows to filter and pick.

Their defaults come from the plugin's settings (`root`, `depth` 1 to 6, `terminal`; declared in `plugin.toml`, shown in Settings › Plugins): `--root` defaults to `~/Projects`; `--terminal` to `$TERMINAL`, else `xdg-terminal-exec`, started with the repo as its working folder (kitty, foot, alacritty and wezterm open their shell there).

## Placing it

`config.toml` (this repo cloned to `~/code/plugins`; it needs a `python3` and `git` on PATH):
```toml
[bar]
entries = ["workspaces", "spacer", "plugin:git-repos", "clock"]

[plugins.git-repos]
src = "~/code/plugins/git-repos"
settings = { root = "~/Projects", terminal = "kitty" }
```

Nix (home-manager, with this repo (`github:spectra-org/plugins`) as a flake input `spectra-plugins`; the package is the plugin's folder and brings its Python and git):
```nix
programs.spectra.plugins.git-repos = {
    package = inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.git-repos;
    settings = { root = "~/Projects"; terminal = "kitty"; };
};
programs.spectra.shell.settings.bar.entries = ["workspaces" "spacer" "plugin:git-repos" "clock"];
```

Running: `spectra plugin list`; its log (git's errors, a failed run) in `~/.local/state/spectra/plugins/git-repos.log`.

`example.toml` holds the config snippet with `@src@` for this folder: `tools/try` in this repo merges it into a temporary copy of your config.
