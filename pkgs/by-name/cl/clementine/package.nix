{
  lib,
  stdenv,
  fetchFromGitHub,
  boost,
  cmake,
  chromaprint,
  gettext,
  glib,
  glib-networking,
  gst_all_1,
  libxml2,
  qt6,
  taglib,
  fftw,
  libGLU,
  sqlite,
  zlib,
  libgpod,
  libplist,
  usbmuxd,
  libmtp,
  libpulseaudio,
  libcdio,
  protobuf,
  pkg-config,
  sparsehash,
  versionCheckHook,
  config,
  alsa-lib,

  withIpod ? config.clementine.ipod or false,
  withMTP ? config.clementine.mtp or true,
  withCD ? config.clementine.cd or true,
  withCloud ? config.clementine.cloud or true,
}:
let
  gst_plugins = with gst_all_1; [
    gst-plugins-base
    gst-plugins-good
    gst-plugins-ugly
    gst-libav
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "clementine";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.4.8";
=======
<<<<<<< HEAD
  version = "1.4.8";
=======
  version = "1.4.9";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.9";
=======
  version = "1.4.8";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "clementine-player";
    repo = "Clementine";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-rzF7NT1ymwbm47QO9UcmENz97zvUKRWVFeGlbDDmA44=";
=======
<<<<<<< HEAD
    hash = "sha256-rzF7NT1ymwbm47QO9UcmENz97zvUKRWVFeGlbDDmA44=";
=======
    hash = "sha256-FQfVddvY7lMd8LRq+XhM0OUvvxhDTCmpZVEqiPsMZV8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-FQfVddvY7lMd8LRq+XhM0OUvvxhDTCmpZVEqiPsMZV8=";
=======
    hash = "sha256-rzF7NT1ymwbm47QO9UcmENz97zvUKRWVFeGlbDDmA44=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    gettext
    pkg-config
    protobuf
    qt6.qttools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    boost
    chromaprint
    fftw
    gettext
    glib
    glib-networking
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-bad
    gst_all_1.gstreamer
    libxml2
    protobuf
    qt6.qtbase
    qt6.qt5compat
    qt6.qtsvg
    sqlite
    taglib
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libGLU
    libpulseaudio
    qt6.qtwayland
  ]
  # gst_plugins needed for setup-hooks
  ++ gst_plugins
  ++ lib.optionals withIpod [
    libgpod
    libplist
    usbmuxd
  ]
  ++ lib.optionals withMTP [ libmtp ]
  ++ lib.optionals withCD [ libcdio ]
  ++ lib.optionals withCloud [ sparsehash ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'libprotobuf.a' 'protobuf'
  '';

  cmakeFlags = [
    # Required to match Version.cmake regex: ^(.+)-([0-9]+)-(g[a-f0-9]+)$
    (lib.cmakeFeature "FORCE_GIT_REVISION" "${finalAttrs.version}-0-g0000000")
    (lib.cmakeBool "BUILD_WERROR" false)
    # TODO: use pkgs.libprojectm once projectM 4.2 is released.
    # Requires projectm_opengl_render_frame_fbo (https://github.com/projectM-visualizer/projectm/pull/815)
    (lib.cmakeBool "USE_SYSTEM_PROJECTM" false)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Avoid macdeploy.py/codesign and bundle-relative Qt/GStreamer paths
    (lib.cmakeBool "USE_BUNDLE" false)
    (lib.cmakeFeature "CMAKE_OSX_DEPLOYMENT_TARGET" stdenv.hostPlatform.darwinMinVersion)
    # Qt6DBus is pulled in via qtbase on Darwin, enabling Linux D-Bus/UDisks2/Wiimote backends
    (lib.cmakeBool "ENABLE_DBUS" false)
    (lib.cmakeBool "ENABLE_UDISKS2" false)
    (lib.cmakeBool "ENABLE_WIIMOTEDEV" false)
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    cp -r clementine.app $out/Applications/clementine.app
    rm -f $out/Applications/clementine.app/Contents/Resources/qt.conf
    cp clementine-tagreader $out/Applications/clementine.app/Contents/MacOS/clementine-tagreader
  '';

  preFixup = ''
    qtWrapperArgs+=(
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "$GST_PLUGIN_SYSTEM_PATH_1_0"
      --prefix GIO_EXTRA_MODULES : "${glib-networking.out}/lib/gio/modules"
    )
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/bin
    ln -s ../Applications/clementine.app/Contents/MacOS/clementine $out/bin/clementine
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  # mac::MacMain() initializes NSApplication (_RegisterApplication) before parsing --version, which aborts inside the Darwin sandbox
  doInstallCheck = stdenv.hostPlatform.isLinux;

  meta = {
    changelog = "https://github.com/clementine-player/Clementine/releases/tag/${finalAttrs.src.tag}";
    downloadPage = "https://github.com/clementine-player/Clementine";
    description = "Multiplatform music player";
    homepage = "https://www.clementine-player.org";
    license = lib.licenses.gpl3Plus;
    platforms = with lib.platforms; linux ++ darwin;
    mainProgram = "clementine";
    maintainers = with lib.maintainers; [ phanirithvij ];
  };
})
