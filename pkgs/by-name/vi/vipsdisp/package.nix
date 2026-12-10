{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch2,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook4,
  vips,
  gtk4,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vipsdisp";
  version = "4.2.1";

  src = fetchFromGitHub {
    owner = "libvips";
    repo = "vipsdisp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AYoKeRooY2UVMOO8u8kwQYESqh7qFxUKp10EdhZA4Fg=";
  };

  postPatch = ''
    chmod +x ./meson_post_install.py
    patchShebangs ./meson_post_install.py
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    vips
    gtk4
    python3
  ];

  # No tests implemented.
  doCheck = false;

  meta = {
    homepage = "https://github.com/libvips/vipsdisp";
    changelog = "https://github.com/libvips/vipsdisp/releases/tag/${finalAttrs.src.tag}";
    description = "Tiny image viewer with libvips";
    license = lib.licenses.mit;
    mainProgram = "vipsdisp";
    maintainers = [ ];
    platforms = lib.platforms.unix;
  };
})
