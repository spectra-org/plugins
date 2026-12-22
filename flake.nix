{
    description = "Example plugins for Spectra: a command module, a QML plugin and a process plugin";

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

        # Each example: its kind, what it does, and the file with its
        # essential part (the docs site shows the lines between `docs:start`
        # and `docs:end` comments, `lang` for the highlighting).
        examples = {
            git-repos = {
                kind = "command";
                description = "How many git repos under a folder have uncommitted or unpushed work; the popout lists them, a pick opens a terminal there.";
                excerpt = {
                    path = "git-repos";
                    lang = "python";
                };
            };
            world-clock = {
                kind = "qml";
                description = "The time in other time zones: in the bar, a popout and a desktop widget.";
                excerpt = {
                    path = "Bar.qml";
                    lang = "qml";
                };
            };
            vpn-switch = {
                kind = "process";
                description = "A dummy VPN switch: a menu of connections, a busy state while connecting, a notification. It connects nothing.";
                excerpt = {
                    path = "vpn-switch";
                    lang = "python";
                };
            };
        };
    in {
        # [{ name, kind, description, src (the folder), excerpt, config (example.toml) }]:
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

        formatter = forAll (pkgs: (fmt pkgs).config.build.wrapper);
        checks = forAll (pkgs:
            self.packages.${pkgs.stdenv.hostPlatform.system}
            // {treefmt = (fmt pkgs).config.build.check self;});
    };
}
