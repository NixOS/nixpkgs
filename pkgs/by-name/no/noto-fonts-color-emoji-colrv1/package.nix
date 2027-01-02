{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation {
  pname = "noto-fonts-color-emoji-colrv1";
  version = "2.051-unstable-2026-09-24";

  src = fetchurl {
    url = "https://raw.githubusercontent.com/googlefonts/noto-emoji/refs/tags/v2026-09-24-unicode18_0/2D/fonts/Noto-COLRv1.ttf";
    hash = "sha256-uOJepo24L55NCu6SH0QgvivjmIe9XIk6KtmHEFMfnQw=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm444 "$src" "$out/share/fonts/truetype/Noto-COLRv1.ttf"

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
