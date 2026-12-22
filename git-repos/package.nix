# The plugin's folder (plugin.toml and the script with its Python and git),
# for programs.spectra.plugins.git-repos.package.
{
    stdenvNoCC,
    lib,
    makeWrapper,
    python3,
    git,
}:
stdenvNoCC.mkDerivation {
    pname = "git-repos";
    version = "0.2.0";
    src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [./plugin.toml ./git-repos];
    };
    nativeBuildInputs = [makeWrapper];
    buildInputs = [python3];
    installPhase = ''
        install -Dm644 plugin.toml $out/plugin.toml
        install -Dm755 git-repos $out/git-repos
        wrapProgram $out/git-repos --prefix PATH : ${lib.makeBinPath [git]}
    '';
}
