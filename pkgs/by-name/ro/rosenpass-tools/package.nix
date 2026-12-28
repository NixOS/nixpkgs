{
  lib,
  stdenv,
  makeWrapper,
  installShellFiles,
  bashNonInteractive,
  coreutils,
  findutils,
  gawk,
  rosenpass,
  wireguard-tools,
}:
stdenv.mkDerivation {
  inherit (rosenpass) version src;
  pname = "rosenpass-tools";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
  ];

  # Shebang of the wrapped rp
  buildInputs = [ bashNonInteractive ];

  postInstall = ''
    install -D $src/rp $out/bin/rp
    installManPage $src/doc/rp.1
    wrapProgram $out/bin/rp \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          findutils
          gawk
          rosenpass
          wireguard-tools
        ]
      }
  '';

  meta = rosenpass.meta // {
    description = "Rosenpass tool `rp`, which is a script that wraps the `rosenpass` binary";
    mainProgram = "rp";
  };
}
