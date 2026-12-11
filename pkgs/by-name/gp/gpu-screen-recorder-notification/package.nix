{
  lib,
  stdenv,
  fetchgit,
  gitUpdater,
  gsettings-desktop-schemas,
  libglvnd,
  libx11,
  libxext,
  libxkbcommon,
  libxrandr,
  libxrender,
  makeWrapper,
  meson,
  ninja,
  nixosTests,
  pango,
  pkg-config,
  wayland,
  wayland-scanner,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gpu-screen-recorder-notification";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.11";
=======
<<<<<<< HEAD
  version = "1.3.11";
=======
  version = "1.3.12";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.12";
=======
  version = "1.3.11";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchgit {
    url = "https://repo.dec05eba.com/gpu-screen-recorder-notification";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-fBNZukGrJ8yOfVtFWNelYGFiL4mZlSNuEC7eu5mQiLo=";
=======
<<<<<<< HEAD
    hash = "sha256-fBNZukGrJ8yOfVtFWNelYGFiL4mZlSNuEC7eu5mQiLo=";
=======
    hash = "sha256-voSwa6XhVyjUEu+Y6DwHvx/0tLrD/IO7wtoLgylgAZU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-voSwa6XhVyjUEu+Y6DwHvx/0tLrD/IO7wtoLgylgAZU=";
=======
    hash = "sha256-fBNZukGrJ8yOfVtFWNelYGFiL4mZlSNuEC7eu5mQiLo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  depsBuildBuild = [ pkg-config ];
  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    makeWrapper
    wayland-scanner
  ];
  buildInputs = [
    libglvnd
    pango
    libx11
    libxrandr
    libxrender
    libxkbcommon
    libxext
    wayland
    gsettings-desktop-schemas
  ];

  mesonBuildType = "release";

  postInstall = ''
    wrapProgram "$out/bin/gsr-notify" \
      --prefix XDG_DATA_DIRS : "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}"
  '';

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [ libglvnd ]} $out/bin/.gsr-notify-wrapped
  '';

  passthru = {
    tests.nixos = nixosTests.gpu-screen-recorder;
    updateScript = gitUpdater { };
  };

  meta = {
    description = "Notification in the style of ShadowPlay";
    homepage = "https://git.dec05eba.com/gpu-screen-recorder-notification/about";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      AhmedAmr
      keenanweaver
    ];
    platforms = lib.platforms.linux;
    mainProgram = "gsr-notify";
  };
})
