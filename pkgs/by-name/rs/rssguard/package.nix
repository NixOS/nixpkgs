{
  lib,
  stdenv,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
  buildGoModule,
=======
<<<<<<< HEAD
  buildGoModule,
=======
  fetchGoModules,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchGoModules,
=======
  buildGoModule,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cmake,
  go,
  icu,
  mpv-unwrapped,
  nix-update-script,
  qt6,
  versionCheckHook,
  wrapGAppsHook4,
  writableTmpDirAsHomeHook,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rssguard";
  version = "5.3.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "martinrotter";
    repo = "rssguard";
    tag = finalAttrs.version;
    hash = "sha256-7ek0pISGqBfnhNjykJ6rdgmvlrP3SibjvDAQQ3TRbkg=";
    fetchSubmodules = true;
  };

  # Go modules for rssguard-article-extractor, which is built by CMake
  postPatch = ''
    cp -r ${finalAttrs.passthru.goModules} resources/scripts/standalone/article-extractor/vendor
  '';

  nativeBuildInputs = [
    cmake
    go
    qt6.wrapQtAppsHook
    wrapGAppsHook4
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    icu
    qt6.qt5compat
    qt6.qtbase
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qttools
    qt6.qtwebengine
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    mpv-unwrapped
  ];

  cmakeFlags = [
    (lib.cmakeBool "IS_DEVBUILD" false)
    (lib.cmakeBool "ENABLE_ICU" true)
    (lib.cmakeBool "ENABLE_COMPRESSED_SITEMAP" true)
    (lib.cmakeBool "ENABLE_MEDIAPLAYER_LIBMPV" stdenv.hostPlatform.isLinux)
    (lib.cmakeBool "ENABLE_MEDIAPLAYER_QTMULTIMEDIA" stdenv.hostPlatform.isDarwin)
    (lib.cmakeBool "ENABLE_TESTING" finalAttrs.doCheck)
  ]
  ++
    # Plugins are looked up in <bindir>/../${CMAKE_INSTALL_LIBDIR}/rssguard, so it must be relative
    lib.optionals stdenv.hostPlatform.isLinux [
      (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    ]
  # On macOS, everything is installed into Contents/MacOS relative to the prefix
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "CMAKE_INSTALL_PREFIX" "${placeholder "out"}/Applications/rssguard.app")
    (lib.cmakeFeature "CMAKE_INSTALL_NAME_DIR" "${placeholder "out"}/Applications/rssguard.app/Contents/MacOS")
  ];

  env.GOFLAGS = "-mod=vendor -trimpath";

  dontWrapGApps = true;

  # The hook would also wrap the dylibs installed next to the executable in the bundle
  dontWrapQtApps = stdenv.hostPlatform.isDarwin;

  preFixup = ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    wrapQtApp $out/Applications/rssguard.app/Contents/MacOS/rssguard
    mkdir -p $out/bin
    ln -s $out/Applications/rssguard.app/Contents/MacOS/{rssguard,rssguard-article-extractor} $out/bin/
  '';

  # App-level tests segfault on darwin
  doCheck = !stdenv.hostPlatform.isDarwin;
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckKeepEnvironment = "HOME QT_QPA_PLATFORM";
  preVersionCheck = ''
    export QT_QPA_PLATFORM=offscreen
  '';

  passthru = {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    goModules =
      (buildGoModule {
        pname = "rssguard-article-extractor";
        inherit (finalAttrs) version src;
        modRoot = "resources/scripts/standalone/article-extractor";
        vendorHash = "sha256-ZIiz6iOQ8twqMCLGTXB02mnraJ9ub1bn3otg5h6yQQM=";
      }).goModules;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    goModules = fetchGoModules {
      pname = "rssguard-article-extractor";
      inherit (finalAttrs) version src;
      modRoot = "resources/scripts/standalone/article-extractor";
      hash = "sha256-ZIiz6iOQ8twqMCLGTXB02mnraJ9ub1bn3otg5h6yQQM=";
    };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    goModules =
      (buildGoModule {
        pname = "rssguard-article-extractor";
        inherit (finalAttrs) version src;
        modRoot = "resources/scripts/standalone/article-extractor";
        vendorHash = "sha256-ZIiz6iOQ8twqMCLGTXB02mnraJ9ub1bn3otg5h6yQQM=";
      }).goModules;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Simple RSS/Atom feed reader with online synchronization";
    longDescription = ''
      RSS Guard is a simple, light and easy-to-use RSS/ATOM feed aggregator
      developed using Qt framework and with online feed synchronization support
      for ownCloud/Nextcloud.
    '';
    homepage = "https://github.com/martinrotter/rssguard";
    changelog = "https://github.com/martinrotter/rssguard/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      jluttine
      tebriel
    ];
    mainProgram = "rssguard";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
