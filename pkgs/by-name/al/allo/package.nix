{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  installFonts,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "allo";
  version = "1.2.5";
  __structuredAttrs = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "joshpuckett";
    repo = "allo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uVcH0rLcOy1HPGP/pRxKk+ViuzDUbmwQcA1yv7ir/kY=";
  };

  strictDeps = true;
  nativeBuildInputs = [ installFonts ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Allo typeface";
    homepage = "https://github.com/joshpuckett/allo";
    changelog = "https://github.com/joshpuckett/allo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.ofl;
    maintainers = [ lib.maintainers.gildrb ];
    platforms = lib.platforms.all;
  };
})
