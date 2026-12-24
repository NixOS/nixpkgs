{
  lib,
  fetchFromGitHub,
  nix-update-script,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation {
  pname = "easyrpg-rtp";
  version = "0-unstable-2026-12-11";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "EasyRPG";
    repo = "RTP";
    rev = "d6b275261ef14a3f93ba2923aaf808235ec77401";
    hash = "sha256-LodYu5qO39etFJ7WRvWlRgz/CdsY0jL2i29UidsR9ng=";
  };

  installPhase = ''
    runHook preInstall

    install -Dm644 -t $out/share/doc/easyrpg-rtp AUTHORS.md COPYING
    rm AUTHORS.md COPYING README.md
    mkdir -p $out/share/rtp
    cp -r . $out/share/rtp/2000
    ln -s 2000 $out/share/rtp/2003

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Free replacement for the RPG Maker 2000 and 2003 runtime packages";
    homepage = "https://easyrpg.org/rtp-replacement/";
    license =
      with lib.licenses;
      AND [
        cc-by-40
        cc0
        wtfpl
      ];
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.all;
  };
}
