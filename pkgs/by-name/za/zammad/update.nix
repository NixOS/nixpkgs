{
  stdenvNoCC,
  lib,
  makeWrapper,
  bundix,
  common-updater-scripts,
  xidel,
  jq,
  nix-prefetch-github,
  curl,
  gnutar,
  gzip,
  nixfmt,
}:

stdenvNoCC.mkDerivation rec {
  name = "zammad-update-script";
  installPhase = ''
    mkdir -p $out/bin
    cp ${./update.sh} $out/bin/update.sh
    patchShebangs $out/bin/update.sh
    wrapProgram $out/bin/update.sh --prefix PATH : ${lib.makeBinPath buildInputs}
  '';
  dontUnpack = true;

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [
    bundix
    common-updater-scripts
    xidel
    jq
    nix-prefetch-github
    curl
    gnutar
    gzip
    nixfmt
  ];

  meta = {
    maintainers = [ ];
    description = "Utility to generate Nix expressions for Zammad's dependencies";
    platforms = lib.platforms.unix;
  };
}
