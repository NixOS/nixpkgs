{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "vague-gtk-theme";
  version = "0-unstable-2026-07-10";

  src = fetchFromGitHub {
    owner = "vague-theme";
    repo = "vague-gtk";
    rev = "e5180198074932c1fcca904fa150866a04908e8e";
    hash = "sha256-eEP4r/0Kb7RyB45pSe47bHwAx40gG/3XWGlr/UB7g4g=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/themes
    cp -r Vague Vague-hdpi Vague-xhdpi $out/share/themes/
    install -Dm644 LICENSE $out/share/licenses/vague-gtk-theme/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Dark, low-contrast GTK theme with pastel colors";
    homepage = "https://github.com/vague-theme/vague-gtk";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ vimlinuz ];
    platforms = lib.platforms.linux;
  };
}
