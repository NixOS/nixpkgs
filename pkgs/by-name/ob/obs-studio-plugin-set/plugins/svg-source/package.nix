{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  qt6,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "svg-source";
  version = "1.1.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "FiniteSingularity";
    repo = "svg-source";
    tag = finalAttrs.version;
    hash = "sha256-2cUcMdQ3fkgyOQEbpImoteGOH30anCzJfrwRivZZjVw=";
  };

  buildInputs = [
    obs-studio
    qt6.qtbase
    qt6.qtsvg
  ];

  nativeBuildInputs = [
    cmake
  ];

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_FRONTEND_API" true)
    (lib.cmakeBool "ENABLE_QT" true)
  ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error=nonnull";

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "SVG source plugin for OBS";
    homepage = "https://github.com/FiniteSingularity/svg-source";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ fdeitylink ];
    inherit (obs-studio.meta) platforms;
  };
})
