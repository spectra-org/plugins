# The plugin's folder (plugin.toml, the program with its Python and df, the
# QML), for programs.spectra.plugins.disk-usage.package.
{
    stdenvNoCC,
    lib,
    makeWrapper,
    python3,
    coreutils,
    xdg-utils,
}:
stdenvNoCC.mkDerivation {
    pname = "disk-usage";
    version = "0.1.0";
    src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [./plugin.toml ./disk-usage (lib.fileset.fileFilter (f: f.hasExt "qml") ./.)];
    };
    nativeBuildInputs = [makeWrapper];
    buildInputs = [python3];
    installPhase = ''
        mkdir -p $out
        cp plugin.toml *.qml $out/
        install -Dm755 disk-usage $out/disk-usage
        wrapProgram $out/disk-usage --prefix PATH : ${lib.makeBinPath [coreutils xdg-utils]}
    '';
}
