# The plugin's folder (plugin.toml and the program, its shebang pointed at
# its Python by the fixup), for programs.spectra.plugins.vpn-switch.package.
{
    stdenvNoCC,
    lib,
    python3,
}:
stdenvNoCC.mkDerivation {
    pname = "vpn-switch";
    version = "0.2.0";
    src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [./plugin.toml ./vpn-switch];
    };
    buildInputs = [python3];
    installPhase = ''
        install -Dm644 plugin.toml $out/plugin.toml
        install -Dm755 vpn-switch $out/vpn-switch
    '';
}
