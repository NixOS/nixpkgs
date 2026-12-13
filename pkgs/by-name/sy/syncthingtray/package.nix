{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  kdePackages,
  cpp-utilities,
  boost,
  cmake,
  iconv,
  cppunit,
  syncthing,
  xdg-utils,
  webviewSupport ? true,
  jsSupport ? true,
  kioPluginSupport ? stdenv.hostPlatform.isLinux,
  plasmoidSupport ? stdenv.hostPlatform.isLinux,
  systemdSupport ? stdenv.hostPlatform.isLinux,
  /*
    It is possible to set via this option an absolute exec path that will be
    written to the `~/.config/autostart/syncthingtray.desktop` file generated
    during runtime. Alternatively, one can edit the desktop file themselves after
    it is generated See:
    https://github.com/NixOS/nixpkgs/issues/199596#issuecomment-1310136382
  */
  autostartExecPath ? "syncthingtray",
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "2.1.7";
  pname = "syncthingtray";

  src = fetchFromGitHub {
    owner = "Martchus";
    repo = "syncthingtray";
    rev = "v${finalAttrs.version}";
    hash = "sha256-7yKK27EIzCwuKMPUmv9ekVSrexvKgFQOA3LlrP/9+w4=";
  };

  patches = [
    # https://github.com/Martchus/syncthingtray/issues/463
    (fetchpatch {
      url = "https://github.com/Martchus/syncthingtray/commit/cf2aa323f935041a55a8852a19a63968c832f517.patch";
      hash = "sha256-nE7+RB0Wk6NirljqaCSNPXBxmAvPLMBOzyT+Rl7OkBw=";
    })
    # Fix connector test with Qt >= 6.12.1, included in 2.1.10
    (fetchpatch {
      url = "https://github.com/Martchus/syncthingtray/commit/2f650614eb200c196fda939785416ed6c38301a0.patch";
      hash = "sha256-AmnojjdLSRlCjXV2BXXHCYYxpLl4dvqQaFFysO04kXg=";
    })
  ];

  buildInputs = [
    kdePackages.qtbase
    kdePackages.qtsvg
    cpp-utilities
    kdePackages.qtutilities
    boost
    kdePackages.qtforkawesome
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ iconv ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ kdePackages.qtwayland ]
  ++ lib.optionals webviewSupport [ kdePackages.qtwebengine ]
  ++ lib.optionals jsSupport [ kdePackages.qtdeclarative ]
  ++ lib.optionals kioPluginSupport [ kdePackages.kio ]
  ++ lib.optionals plasmoidSupport [ kdePackages.libplasma ];

  nativeBuildInputs = [
    kdePackages.wrapQtAppsHook
    cmake
    kdePackages.qttools
    # Although these are test dependencies, we add them anyway so that we test
    # whether the test units compile. On Darwin we don't run the tests but we
    # still build them.
    cppunit
    syncthing
  ]
  ++ lib.optionals plasmoidSupport [ kdePackages.extra-cmake-modules ];

  # syncthing server seems to hang on darwin, causing tests to fail.
  doCheck = !stdenv.hostPlatform.isDarwin;
  preCheck = ''
    export QT_QPA_PLATFORM=offscreen
    export QT_PLUGIN_PATH="${lib.getBin kdePackages.qtbase}/${kdePackages.qtbase.qtPluginPrefix}"
  '';
  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    # put the app bundle into the proper place /Applications instead of /bin
    mkdir -p $out/Applications
    mv $out/bin/syncthingtray.app $out/Applications
    # Make binary available in PATH like on other platforms
    ln -s $out/Applications/syncthingtray.app/Contents/MacOS/syncthingtray $out/bin/syncthingtray
  '';
  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  cmakeFlags = [
    (lib.cmakeFeature "QT_PACKAGE_PREFIX" "Qt${lib.versions.major kdePackages.qtbase.version}")
    (lib.cmakeFeature "KF_PACKAGE_PREFIX" "KF${lib.versions.major kdePackages.qtbase.version}")
    (lib.cmakeBool "BUILD_TESTING" (finalAttrs.finalPackage.doCheck or false))
    # See https://github.com/Martchus/syncthingtray/issues/208
    (lib.cmakeBool "EXCLUDE_TESTS_FROM_ALL" false)
    (lib.cmakeFeature "AUTOSTART_EXEC_PATH" autostartExecPath)
    # See https://github.com/Martchus/syncthingtray/issues/42
    (lib.cmakeFeature "QT_PLUGIN_DIR" "${placeholder "out"}/${kdePackages.qtbase.qtPluginPrefix}")
    (lib.cmakeBool "BUILD_SHARED_LIBS" true)
    (lib.cmakeBool "NO_PLASMOID" (!plasmoidSupport))
    (lib.cmakeBool "NO_FILE_ITEM_ACTION_PLUGIN" (!kioPluginSupport))
    (lib.cmakeBool "SYSTEMD_SUPPORT" systemdSupport)
    (lib.cmakeFeature "WEBVIEW_PROVIDER" (if webviewSupport then "webengine" else "none"))
  ];

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ xdg-utils ])
  ];

  meta = {
    homepage = "https://github.com/Martchus/syncthingtray";
    description = "Tray application and Dolphin/Plasma integration for Syncthing";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ doronbehar ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "syncthingtray";
  };
})
