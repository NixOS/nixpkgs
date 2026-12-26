{
  lib,
  stdenv,
  fetchFromGitHub,
  aml,
  cyrus_sasl,
  ffmpeg,
  libGL,
  libdrm,
  libjpeg,
  libpng,
  libxkbcommon,
  lzo,
  libgbm,
  meson,
  ninja,
  openssl,
  pkg-config,
  pixman,
  wayland,
  wayland-scanner,
  zlib,
  nix-update-script,
}:

stdenv.mkDerivation {
  pname = "wlvncc";
  version = "with-aml-v0.3.0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "any1";
    repo = "wlvncc";
    rev = "25a3a6fc65b8810a2207754f3a2e623ce48bedf8";
    hash = "sha256-WrNN+5iqAGyqCg9DnpUfCl9A0rYMkLA/tx1nwb5/5L0=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wayland-scanner
  ];

  buildInputs = [
    aml
    cyrus_sasl
    ffmpeg
    libGL
    libdrm
    libjpeg
    libpng
    libxkbcommon
    lzo
    libgbm
    openssl
    pixman
    wayland
    zlib
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Wayland Native VNC Client";
    homepage = "https://github.com/any1/wlvncc";
    license = with lib.licenses; [
      isc
      gpl2Only
    ];
    maintainers = with lib.maintainers; [ teutat3s ];
    platforms = lib.platforms.linux;
    mainProgram = "wlvncc";
  };
}
