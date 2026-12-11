{
  lib,
  stdenv,
  addDriverRunpath,
  dbus,
  desktop-file-utils,
  fetchgit,
  gitUpdater,
  gpu-screen-recorder,
  gpu-screen-recorder-notification,
  gsettings-desktop-schemas,
  libcap,
  libdrm,
  libglvnd,
  libpulseaudio,
  libva,
  libx11,
  libxcomposite,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  linuxHeaders,
  makeWrapper,
  meson,
  ninja,
  nixosTests,
  pango,
  pkg-config,
  wayland,
  wayland-scanner,
  wrapperDir ? "/run/wrappers/bin",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gpu-screen-recorder-ui";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.0.1";
=======
<<<<<<< HEAD
  version = "2.0.1";
=======
  version = "2.0.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.0.3";
=======
  version = "2.0.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchgit {
    url = "https://repo.dec05eba.com/gpu-screen-recorder-ui";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-OTWMMeCdc6GvpdRdj6TDyggL+zCMa24I3e4O0wNtfwA=";
=======
<<<<<<< HEAD
    hash = "sha256-OTWMMeCdc6GvpdRdj6TDyggL+zCMa24I3e4O0wNtfwA=";
=======
    hash = "sha256-O9NOBXfyZAZbg+80Iqfl1NGxNt5D/AC29CQVCsCpPww=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-O9NOBXfyZAZbg+80Iqfl1NGxNt5D/AC29CQVCsCpPww=";
=======
    hash = "sha256-OTWMMeCdc6GvpdRdj6TDyggL+zCMa24I3e4O0wNtfwA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  depsBuildBuild = [ pkg-config ];
  nativeBuildInputs = [
    addDriverRunpath
    meson
    ninja
    pkg-config
    makeWrapper
    desktop-file-utils
    wayland-scanner
  ];
  buildInputs = [
    libx11
    libxrandr
    libxrender
    libxkbcommon
    libxcomposite
    libxfixes
    libxext
    libxi
    libxcursor
    libglvnd
    libpulseaudio
    libdrm
    dbus
    linuxHeaders
    wayland
    pango
    libcap
    gsettings-desktop-schemas
    gpu-screen-recorder.ffmpeg
    libva
  ];

  mesonBuildType = "release";
  mesonFlags = [
    # must be handled in the nixos module as extra file permissions are stripped in the nix store
    (lib.mesonBool "capabilities" false)
  ];

  postInstall =
    let
      gpu-screen-recorder-wrapped = gpu-screen-recorder.override {
        inherit wrapperDir;
      };
    in
    ''
      wrapProgram "$out/bin/gsr-ui" \
        --prefix XDG_DATA_DIRS : "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}" \
        --prefix PATH : "${wrapperDir}" \
        --suffix PATH : "${
          lib.makeBinPath [
            gpu-screen-recorder-wrapped
            gpu-screen-recorder-notification
          ]
        }"
    '';

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [ libglvnd ]} $out/bin/.gsr-ui-wrapped
    addDriverRunpath $out/libexec/gsr-ui/gsr-video-{editor,player,thumbnailer}
  '';

  passthru = {
    tests.nixos = nixosTests.gpu-screen-recorder;
    updateScript = gitUpdater { };
  };

  meta = {
    description = "Fullscreen overlay UI for GPU Screen Recorder in the style of ShadowPlay";
    homepage = "https://git.dec05eba.com/gpu-screen-recorder-ui/about";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      AhmedAmr
      keenanweaver
    ];
    platforms = lib.platforms.linux;
    mainProgram = "gsr-ui";
  };
})
