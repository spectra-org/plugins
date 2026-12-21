# The script with its Python and git.
{
    stdenvNoCC,
    lib,
    makeWrapper,
    python3,
    git,
}:
stdenvNoCC.mkDerivation {
    pname = "git-repos";
    version = "0.1.0";
    src = lib.fileset.toSource {
        root = ./.;
        fileset = ./git-repos;
    };
    nativeBuildInputs = [makeWrapper];
    buildInputs = [python3];
    installPhase = ''
        install -Dm755 git-repos $out/bin/git-repos
        wrapProgram $out/bin/git-repos --prefix PATH : ${lib.makeBinPath [git]}
    '';
    meta.mainProgram = "git-repos";
}
