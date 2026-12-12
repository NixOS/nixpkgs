{
  lib,
  stdenv,
  fetchFromGitHub,
  obs-studio,
  cmake,
  qt6,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-multi-rtmp";
  version = "0.7.4.5";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sorayuki";
    repo = "obs-multi-rtmp";
    tag = finalAttrs.version;
    hash = "sha256-A0hhbdfpCZZedXt6pWOGA3h2TdpzYccm8do7OgAe2vY=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_QT" true)
    (lib.cmakeBool "ENABLE_FRONTEND_API" true)
    (lib.cmakeBool "CMAKE_COMPILE_WARNING_AS_ERROR" false)
  ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/sorayuki/obs-multi-rtmp/";
    changelog = "https://github.com/sorayuki/obs-multi-rtmp/releases/tag/${finalAttrs.version}";
    description = "Multi-site simultaneous broadcast plugin for OBS Studio";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      jk
      mistyttm
    ];
    inherit (obs-studio.meta) platforms;
  };
})
