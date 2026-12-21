# The program with its Python (the fixup points its shebang there).
{
    stdenvNoCC,
    lib,
    python3,
}:
stdenvNoCC.mkDerivation {
    pname = "vpn-switch";
    version = "0.1.0";
    src = lib.fileset.toSource {
        root = ./.;
        fileset = ./vpn-switch;
    };
    buildInputs = [python3];
    installPhase = "install -Dm755 vpn-switch $out/bin/vpn-switch";
    meta.mainProgram = "vpn-switch";
}
