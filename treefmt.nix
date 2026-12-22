# nix fmt and its check: Nix, TOML and the shell script; the Python, the QML
# and Markdown are left as written. Every formatter setting lives here, none
# in per-tool files.
{
    projectRootFile = "flake.nix";
    settings.global.on-unmatched = "info";
    programs = {
        alejandra = {
            enable = true;
            settings.indentation = "FourSpaces";
        };
        taplo.enable = true;
        shfmt = {
            enable = true;
            indent_size = 4;
            simplify = true;
            includes = ["tools/try"];
        };
    };
}
