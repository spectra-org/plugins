{
    description = "Example plugins for Spectra: a program, a look, and both";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        treefmt-nix = {
            url = "github:numtide/treefmt-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = {
        self,
        nixpkgs,
        treefmt-nix,
    }: let
        inherit (nixpkgs) lib;
        systems = ["x86_64-linux" "aarch64-linux"];
        forAll = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
        fmt = pkgs: treefmt-nix.lib.evalModule pkgs ./treefmt.nix;

        # Each example: its parts (`program` with its mode, `look`), what it
        # does, and the file with its essential part (the docs site shows the lines between `docs:start`
        # and `docs:end` comments, `lang` for the highlighting).
        examples = {
            git-repos = {
                parts = ["program"];
                mode = "interval";
                description = "Counts your git repos with unsaved or unpushed work; the popup lists them.";
                excerpt = {
                    path = "git-repos";
                    lang = "python";
                };
            };
            world-clock = {
                parts = ["look"];
                description = "The time in other cities, in the bar, a popup and a desktop widget.";
                excerpt = {
                    path = "Bar.qml";
                    lang = "qml";
                };
            };
            vpn-switch = {
                parts = ["program"];
                mode = "running";
                description = "A pretend VPN switch: pick a connection in the popup. It connects nothing.";
                excerpt = {
                    path = "vpn-switch";
                    lang = "python";
                };
            };
            disk-usage = {
                parts = ["program" "look"];
                mode = "running";
                description = "How full your disks are: a ring in the bar, a bar per disk in the popup. A click opens one.";
                excerpt = {
                    path = "disk-usage";
                    lang = "python";
                };
            };
        };
    in {
        # [{ name, parts, mode, description, src (the folder), excerpt, config (example.toml) }]:
        # what the docs site's Plugins page is generated from.
        lib.examples =
            lib.mapAttrsToList (name: e:
                e
                // {
                    inherit name;
                    src = ./. + "/${name}";
                    config = "example.toml";
                })
            examples;

        packages = forAll (pkgs: lib.mapAttrs (name: _: pkgs.callPackage (./. + "/${name}/package.nix") {}) examples);

        # The editor's qmlls runs outside this shell: .qmlls.ini (git-ignored) gives it Qt's and
        # Quickshell's QML, and `import Spectra` through .qmlls/Spectra, a link to the plugin api of
        # the shell checkout ($SPECTRA_TRY_SHELL, else ../shell).
        devShells = forAll (pkgs: {
            default = pkgs.mkShell {
                shellHook = ''
                    (cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" && mkdir -p .qmlls &&
                      api=$(realpath -m "''${SPECTRA_TRY_SHELL:-../shell}/shell/modules/plugins/api") &&
                      { [ -d "$api" ] || echo "qmlls: no shell checkout, so 'import Spectra' stays unresolved: $api" >&2; } &&
                      ln -sfn "$api" .qmlls/Spectra &&
                      printf '[General]\nimportPaths=%s:%s/.qmlls\nno-cmake-calls=true\n' \
                        "${pkgs.qt6.qtdeclarative}/lib/qt-6/qml:${pkgs.quickshell}/lib/qt-6/qml" "$PWD" >.qmlls.ini)
                '';
            };
        });

        formatter = forAll (pkgs: (fmt pkgs).config.build.wrapper);
        checks = forAll (pkgs:
            self.packages.${pkgs.stdenv.hostPlatform.system}
            // {treefmt = (fmt pkgs).config.build.check self;});
    };
}
