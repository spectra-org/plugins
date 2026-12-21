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

        # Each example: its kind and the files a reader starts with (the
        # docs site shows them in this order, `lang` for the highlighting).
        examples = {
            git-repos = {
                kind = "command";
                files = [
                    {
                        path = "git-repos";
                        lang = "python";
                    }
                ];
            };
            world-clock = {
                kind = "qml";
                files = map (path: {
                    inherit path;
                    lang = lib.last (lib.splitString "." path);
                }) ["plugin.toml" "Zones.qml" "ZoneList.qml" "Bar.qml" "Popout.qml" "Widget.qml"];
            };
            vpn-switch = {
                kind = "process";
                files = [
                    {
                        path = "plugin.toml";
                        lang = "toml";
                    }
                    {
                        path = "vpn-switch";
                        lang = "python";
                    }
                ];
            };
        };
    in {
        # [{ name, kind, src (the folder), files, config (example.toml) }]:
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
