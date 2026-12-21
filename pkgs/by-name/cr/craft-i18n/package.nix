{
  fetchFromGitHub,
  lib,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation {
  pname = "craft-i18n";
  version = "0-unstable-2026-12-09";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "craft-i18n";
    rev = "02f5956811881daad9ea25c87501671b1e140a97";
    hash = "sha256-MjNf1dHIN4O6XhiqqzZd+hZG64CJPTJn7jluCg1xYdE=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -R locales language-data $out/

    runHook postInstall
  '';

  meta = {
    description = "Shared translations and proofing language data for the ArtCraft suite (CRAFT_I18N_DIR)";
    homepage = "https://github.com/storytold/craft-i18n";
    license = lib.licenses.OR [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    maintainers = with lib.maintainers; [ cleboost ];
    platforms = lib.platforms.all;
  };
}
