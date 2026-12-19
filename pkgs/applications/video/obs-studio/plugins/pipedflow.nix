{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  obs-studio,
  pipewire,
  pkg-config,
  libdrm,
  libGL,
  jq,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "pipedflow";
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "tasokait";
    repo = "obs-pwvideo";
    rev = finalAttrs.version;
    sha256 = "sha256-ROu6u8p0z97aWMS4hNs4M1H5GjrMrJ7au4yWGtqDh+I=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    jq
  ];

  buildInputs = [
    obs-studio
    pipewire
    libdrm
    libGL
  ];

  buildspec = {
    name = finalAttrs.pname;
  };

  preConfigure = ''
    jq '. + $ARGS.positional[0]' ${finalAttrs.src}/buildspec.json --jsonargs ${lib.escapeShellArg (builtins.toJSON finalAttrs.buildspec)} > ./buildspec.json
  '';

  cmakeFlags = [
    "-DCMAKE_INSTALL_LIBDIR=./lib"
    "-DCMAKE_INSTALL_DATADIR=./share"
  ];

  meta = {
    description = "OBS generic PipeWire video source";
    homepage = "https://github.com/tasokait/obs-pwvideo";
    maintainers = with lib.maintainers; [
      liquidnya
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
