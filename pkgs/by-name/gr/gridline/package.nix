{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  autoPatchelfHook,
  SDL2,
  libGL,
  alsa-lib,
  libjack2,
  libx11,
  dbus,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gridline";
  version = "0.8.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "lolitemaultes";
    repo = "Gridline";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1xWeHGiHyiasidINwlDAYv2XQiL5t4/qTTfLvLrdSU4=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    autoPatchelfHook
  ];

  buildInputs = [
    SDL2
    libGL
    alsa-lib
    libjack2
    libx11
  ];

  runtimeDependencies = map lib.getLib [
    libjack2
    libx11
    libGL
    dbus
    wayland
  ];

  cmakeFlags = [
    "-DGRIDLINE_DEV_ASSETS=OFF"
  ];

  meta = {
    description = "Free open source music workstation built around the grid";
    homepage = "https://github.com/lolitemaultes/Gridline";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "gridline-app";
    maintainers = with lib.maintainers; [ aln730 ];
  };
})
