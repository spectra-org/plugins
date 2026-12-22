# The plugin folder alone (plugin.toml and the QML), for
# programs.spectra.plugins.world-clock.package.
{
    runCommand,
    lib,
}:
runCommand "world-clock" {
    src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [./plugin.toml (lib.fileset.fileFilter (f: f.hasExt "qml") ./.)];
    };
} ''
    mkdir $out
    cp $src/plugin.toml $src/*.qml $out/
''
