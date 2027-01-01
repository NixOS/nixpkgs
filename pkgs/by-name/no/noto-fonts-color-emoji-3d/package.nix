{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation {
  pname = "noto-fonts-color-emoji-3d";
  version = "2.051-unstable-2026-09-24";

  src = fetchurl {
    url = "https://media.githubusercontent.com/media/googlefonts/noto-emoji/refs/tags/v2026-09-24-unicode18_0/3D/fonts/Noto-3D-192.ttf";
    hash = "sha256-J44U38LH9Sj0Kn59NOseMCJQ1rQA4PzrB6StLacrYXo=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm444 "$src" "$out/share/fonts/truetype/Noto-3D.ttf"

    runHook postInstall
  '';

  meta = {
    description = "Color emoji font";
    homepage = "https://github.com/googlefonts/noto-emoji";
    license = with lib.licenses; [
      ofl
      asl20
    ];
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      shadowrz
    ];
  };
}
