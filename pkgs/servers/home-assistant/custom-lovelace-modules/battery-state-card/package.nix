{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage (finalAttrs: {
  pname = "battery-state-card";
  version = "4.5.0";

  src = fetchFromGitHub {
    owner = "maxwroc";
    repo = "battery-state-card";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dgYpiLKLLd/eLJU1WImmYNS/jfEZ0Jv4feT8Bs7dREQ=";
  };

  npmDepsHash = "sha256-LSpP34E9I4gGTxeupk9Jh0OBwH1P6ioXVnQeAKAGS50=";

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = 1;
  };

  installPhase = ''
    runHook preInstall

    install ./dist/battery-state-card.js -Dt $out

    runHook postInstall
  '';

  meta = {
    description = "Battery state card for Home Assistant";
    homepage = "https://github.com/maxwroc/battery-state-card";
    changelog = "https://github.com/maxwroc/battery-state-card/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    platforms = lib.platforms.all;
  };
})
