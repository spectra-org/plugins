# git-repos

A [Spectra](https://github.com/spectra-org/shell) command module (`[[bar.custom]]`, [how command modules work](https://github.com/spectra-org/shell/blob/master/docs/plugins/command.md)): how many git repos under a folder have uncommitted changes or unpushed commits. Hover or click the entry: the popout lists them with what is open ("3 changed · 2 ahead"); pick one to open a terminal in it.

It only reads: `git status` per repo (without taking git's index lock), never a fetch, so "ahead" is against what your clone last saw of its upstream. It searches `--depth` levels down (default 3), skips hidden folders (`.worktrees`, `.cache`), `node_modules`, `target`, `result`, `venv`, and does not look inside a repo for more repos. The popout shows at most 50.

One Python file, `git-repos`, with three commands:
```
git-repos [--root DIR] [--depth N] [--terminal PROGRAM] status   # the bar's line
git-repos [--root DIR] [--depth N] [--terminal PROGRAM] menu     # the popout's rows
git-repos [--terminal PROGRAM] open DIR                          # what a picked row runs
```
`--root` defaults to `~/Projects`; `--terminal` to `$TERMINAL`, else `xdg-terminal-exec`, started with the repo as its working folder (kitty, foot, alacritty and wezterm open their shell there).

## Placing it

`config.toml` (this repo cloned to `~/code/plugins`):
```toml
[bar]
entries = ["workspaces", "spacer", "custom:git-repos", "clock"]

[[bar.custom]]
name = "git-repos"
exec = "~/code/plugins/git-repos/git-repos --root ~/Projects --terminal kitty status"
menu = "~/code/plugins/git-repos/git-repos --root ~/Projects --terminal kitty menu"
interval = 30
```

Nix (home-manager, with this repo (`github:spectra-org/plugins`) as a flake input `spectra-plugins`; the package brings its Python and git):
```nix
programs.spectra.shell.settings.bar = let
    git-repos = "${inputs.spectra-plugins.packages.${pkgs.stdenv.hostPlatform.system}.git-repos}/bin/git-repos --root ~/Projects --terminal kitty";
in {
    entries = ["workspaces" "spacer" "custom:git-repos" "clock"];
    custom = [{
        name = "git-repos";
        exec = "${git-repos} status";
        menu = "${git-repos} menu";
        interval = 30;
    }];
};
```

Running: `spectra plugin list`; its log (git's errors, a failed run) in `~/.local/state/spectra/plugins/git-repos.log`.

`example.toml` holds the config snippet with `@src@` for this folder: `tools/try` in this repo merges it into a temporary copy of your config.
