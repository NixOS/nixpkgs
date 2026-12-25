{
  lib,
  stdenv,
  fetchFromGitHub,
  obs-studio,
  cmake,
  curl,
  nlohmann_json,
  qt6,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-advanced-masks";
  version = "1.6.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "FiniteSingularity";
    repo = "obs-advanced-masks";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WlFLlVXrxCYVE4SxvwemjgMZXI8NGshl/sX7034qYK8=";
  };

  buildInputs = [
    curl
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
    # Use our nlohmann_json instead of downloading it at configure time
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_JSON" "${nlohmann_json.src}")
  ];

  # nlohmann_json uses char_traits<unsigned char>, which is deprecated in libc++
  env.NIX_CFLAGS_COMPILE = "-Wno-error=deprecated-declarations";

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Advanced Masking Plugin for OBS";
    homepage = "https://github.com/FiniteSingularity/obs-advanced-masks";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      rytswd
      mistyttm
    ];
    mainProgram = "obs-advanced-masks";
    inherit (obs-studio.meta) platforms;
  };
})
