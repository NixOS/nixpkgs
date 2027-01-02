{
  lib,
  SDL2,
  SDL2_image,
  SDL2_ttf,
  alsa-lib,
  fetchFromGitHub,
  glibmm_2_4,
  gtk3,
  libGL,
  libGLU,
  meson,
  ninja,
  pkg-config,
  python3,
  sqlite,
  stdenv,
  wrapGAppsHook3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "linthesia";
  version = "0.8.0-unstable-2023-05-23";

  src = fetchFromGitHub {
    owner = "linthesia";
    repo = "linthesia";
    rev = "1f2701241f8865c2f5c14a97b81ae64884cf0396";
    hash = "sha256-3uPcpDUGtAGW9q/u8Cn+0bNqikII1Y/a0PKARW/5nao=";
  };

  postPatch = ''
    patchShebangs meson_post_install.py
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    python3
    wrapGAppsHook3
  ];
  buildInputs = [
    libGL
    libGLU
    alsa-lib
    glibmm_2_4
    sqlite
    SDL2
    SDL2_ttf
    SDL2_image
    gtk3.out # icon cache
  ];

  meta = {
    description = "Game of playing music using a MIDI keyboard following a MIDI file";
    mainProgram = "linthesia";
    inherit (finalAttrs.src.meta) homepage;
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
})
