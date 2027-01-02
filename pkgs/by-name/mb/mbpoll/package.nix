{
  lib,
  stdenv,
  cmake,
  pkg-config,
  fetchFromGitHub,
  libmodbus,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mbpoll";
  version = "1.5.4";

  src = fetchFromGitHub {
    owner = "epsilonrt";
    repo = "mbpoll";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Dzitr5zwkXztRDQ5l0Cb9JRf7sugYPBRKmibREWtfIc=";
  };

  buildInputs = [ libmodbus ];
  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command line utility to communicate with ModBus slave (RTU or TCP)";
    homepage = "https://epsilonrt.fr";
    changelog = "https://github.com/epsilonrt/mbpoll/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ kamadorueda ];
    mainProgram = "mbpoll";
    platforms = lib.platforms.linux;
  };
})
