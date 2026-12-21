# nix fmt and its check: Nix, TOML and the shell script; the Python, the QML
# and Markdown are left as written.
{
    projectRootFile = "flake.nix";
    settings.global.on-unmatched = "info";
    programs = {
        alejandra.enable = true;
        taplo.enable = true;
        shfmt = {
            enable = true;
            includes = ["tools/try"];
        };
    };
}
