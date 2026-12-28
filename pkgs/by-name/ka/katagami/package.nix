{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
  nix-update-script,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "katagami";
  version = "2.0.1";
  __structuredAttrs = true;

  # The full family: Sans, Round, Text, Serif and Mono in every script the
  # release covers, CJK included. Per-script zips are the same files split up.
  src = fetchzip {
    url = "https://github.com/Kevin-Liu-01/Katagami/releases/download/v${finalAttrs.version}/Katagami-${finalAttrs.version}.zip";
    hash = "sha256-8Ig0es6RoalcPKqxKrTKGxokMlPmA6vkEc279cIuUOw=";
  };

  strictDeps = true;
  nativeBuildInputs = [ installFonts ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Katagami type family: Sans, Round, Text, Serif and Mono";
    homepage = "https://katagami.kevinliu.studio";
    changelog = "https://github.com/Kevin-Liu-01/Katagami/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.ofl;
    maintainers = [ lib.maintainers.gildrb ];
    platforms = lib.platforms.all;
  };
})
