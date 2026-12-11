{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  pkg-config,
  obs-studio,
  libGL,
  qt6,
  flatbuffers,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-hyperion";
  version = "1.0.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hyperion-project";
    repo = "hyperion-obs-plugin";
    tag = finalAttrs.version;
    hash = "sha256-UAfjafoZhhhHRSo+eUBLhHaCmn2GYFcYyRb9wHIp/9I=";
  };

  nativeBuildInputs = [
    cmake
    flatbuffers
    pkg-config
  ];

  buildInputs = [
    obs-studio
    flatbuffers
    libGL
    qt6.qtbase
  ];

  dontWrapQtApps = true;

  patches = [ ./check-state-changed.patch ];

  cmakeFlags = [
    (lib.cmakeFeature "OBS_SOURCE" "${obs-studio.src}")
    (lib.cmakeBool "GLOBAL_INSTALLATION" true)
    (lib.cmakeBool "USE_SYSTEM_FLATBUFFERS_LIBS" true)
  ];

  env.NIX_CFLAGS_COMPILE = toString [ "-Wno-error" ];

  preConfigure = ''
    rm -rf external/flatbuffers
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio plugin to connect to a Hyperion.ng server";
    homepage = "https://github.com/hyperion-project/hyperion-obs-plugin";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      algram
      mistyttm
    ];
    inherit (obs-studio.meta) platforms;
  };
})
