{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  alsa-lib,
  cmake,
  ffmpeg,
  flac,
  game-music-emu,
  gtest,
  icu,
  jack2,
  kdePackages,
  kdsingleapplication,
  libarchive,
  libcdio,
  libcdio-paranoia,
  libebur128,
  libopenmpt,
  libprojectm,
  libpulseaudio,
  libsndfile,
  libvorbis,
  libx11,
  libxcb,
  mpg123,
  nix-update-script,
  opusfile,
  pipewire,
  pkg-config,
  soundtouch,
  soxr,
  taglib,
  versionCheckHook,
  zlib,
  # Select bundled plugins to build. Leave empty for the default set, use none for no plugins, or use a semicolon/comma-separated list of plugin names to include or -name entries to exclude
  pluginSelection ? "",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fooyin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.16.0";
=======
<<<<<<< HEAD
  version = "0.16.0";
=======
  version = "0.16.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.16.2";
=======
  version = "0.16.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "fooyin";
    repo = "fooyin";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-U+L1kJW3YqK2WWl5HErEKMqUYFXiHDaRV6g+ACyC3qA=";
=======
<<<<<<< HEAD
    hash = "sha256-U+L1kJW3YqK2WWl5HErEKMqUYFXiHDaRV6g+ACyC3qA=";
=======
    hash = "sha256-NTVNtHVqIBRoC/sLtiQORj1OHTxbJ03mAizErQljqrs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-NTVNtHVqIBRoC/sLtiQORj1OHTxbJ03mAizErQljqrs=";
=======
    hash = "sha256-U+L1kJW3YqK2WWl5HErEKMqUYFXiHDaRV6g+ACyC3qA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    kdePackages.qttools
    kdePackages.wrapQtAppsHook
  ];

  buildInputs = [
    # list from fooyin's BUILD.md
    kdePackages.qcoro
    kdePackages.qtbase
    kdePackages.qtsvg
    kdePackages.qtwayland
    taglib
    ffmpeg
    icu
    kdsingleapplication
    zlib
    libarchive
    libx11
    libxcb
    # output plugins
    alsa-lib
    jack2
    pipewire
    libpulseaudio
    SDL2
    # input plugins
    libsndfile
    flac
    mpg123
    opusfile
    libvorbis
    libopenmpt
    game-music-emu
    libebur128
    libcdio
    libcdio-paranoia
    soundtouch
    soxr
    libprojectm
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.finalPackage.doCheck)
    # we need INSTALL_FHS to be true as the various artifacts are otherwise just dumped in the root
    # of $out and the fixupPhase cleans things up anyway
    (lib.cmakeBool "INSTALL_FHS" true)
    (lib.cmakeFeature "PLUGIN_SELECTION" pluginSelection)
  ];

  env.LANG = "C.UTF-8";

  doCheck = true;
  checkInputs = [ gtest ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Customisable music player";
    homepage = "https://www.fooyin.org/";
    changelog = "https://github.com/fooyin/fooyin/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      peterhoeg
      alden
      keenanweaver
    ];
    platforms = lib.platforms.linux;
    mainProgram = "fooyin";
    downloadPage = "https://github.com/fooyin/fooyin";
  };
})
