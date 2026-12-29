{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  qt6,
  SDL2,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-ptz";
  version = "0.19.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "glikely";
    repo = "obs-ptz";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8aV/kPYDSFX8SHJA0opQiGTBC7n/bGavzk9GB0lHWno=";
  };

  # The version is taken from `git describe`, which is unavailable in the sandbox
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'COMMAND git describe --tags --dirty' 'COMMAND echo ${finalAttrs.version}'
    # Qt deprecated Q_OS_MAC: https://github.com/glikely/obs-ptz/pull/473
    substituteInPlace shared/qjoysticks/QJoysticks/SDL_Joysticks.cpp \
      --replace-fail 'defined Q_OS_MAC' 'defined Q_OS_MACOS'
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    obs-studio
    qt6.qtbase
    qt6.qtserialport
    qt6.qtsvg
    SDL2
  ];

  # SDL's immintrin.h include clashes with the SIMDe aliases pulled in by libobs
  env.NIX_CFLAGS_COMPILE = "-DSDL_DISABLE_IMMINTRIN_H";

  dontWrapQtApps = true;

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_SERIALPORT" true)
    (lib.cmakeBool "ENABLE_JOYSTICK" true)
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };

  meta = {
    description = "Plugin for OBS Studio to control pan, tilt and zoom cameras";
    homepage = "https://github.com/glikely/obs-ptz";
    changelog = "https://github.com/glikely/obs-ptz/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
