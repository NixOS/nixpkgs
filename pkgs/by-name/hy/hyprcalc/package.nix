{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  pkg-config,
  gtest,
  hyprtoolkit,
  hyprutils,
  libqalculate,
  libdrm,
  libxkbcommon,
  pixman,
  version ? "git",
}:
stdenv.mkDerivation {
  pname = "hyprcalc";
  inherit version;

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprcalc";
    rev = "63f961e197c12582c0e806772cde1f0626d9f053";
    hash = "sha256-bWi5uosdLKNr6PNNFQj6M/2muvvxigfDRhah3ZWbkWM=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    gtest
    hyprtoolkit
    hyprutils
    libqalculate
    libdrm
    libxkbcommon
    pixman
  ];

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/hyprwm/hyprcalc";
    description = "A calculator for Wayland compositors";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    mainProgram = "hyprcalc";
    maintainers = with lib.maintainers; [
      thegrayarea
    ];
  };
}
