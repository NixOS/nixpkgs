{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  perl,
  wrapGAppsHook3,
  qt6,
  qt6Packages,
  calcmysky,
  indilib,
  libnova,
  exiv2,
  nlopt,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  gitUpdater,
  md4c,
  withQtWebEngine ? lib.meta.availableOn stdenv.hostPlatform qt6.qtwebengine,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "stellarium";
  version = "26.4";

  src = fetchFromGitHub {
    owner = "Stellarium";
    repo = "stellarium";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r+UEgrlOEUatHafN6fjZDbztp9A9mxCjKny3RYBUjIY=";
  };

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'SET(CMAKE_INSTALL_PREFIX "''${PROJECT_BINARY_DIR}/Stellarium.app/Contents")' \
                'SET(CMAKE_INSTALL_PREFIX "${placeholder "out"}/Applications/Stellarium.app/Contents")'
    substituteInPlace src/CMakeLists.txt \
      --replace-fail "\''${_qt_bin_dir}/../" "${qt6.qtmultimedia}/lib/qt-6/"
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    perl
    wrapGAppsHook3
    qt6.wrapQtAppsHook
    qt6.qttools
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtcharts
    qt6.qtpositioning
    qt6.qtmultimedia
    qt6.qtserialport
    qt6.qtspeech
    calcmysky
    qt6Packages.qxlsx
    indilib
    libnova
    exiv2
    md4c
    nlopt
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    qt6.qtwayland
  ]
  ++ lib.optionals withQtWebEngine [
    qt6.qtwebengine
  ];

  preConfigure = lib.optionalString stdenv.hostPlatform.isDarwin ''
    export LC_ALL=en_US.UTF-8
  '';

  # fatal error: 'QtSerialPort/QSerialPortInfo' file not found
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isDarwin "-F${qt6.qtserialport}/lib";

  cmakeFlags = [ (lib.cmakeBool "ENABLE_TESTING" true) ];

  doCheck = true;

  dontWrapGApps = true;

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    makeWrapper $out/Applications/Stellarium.app/Contents/MacOS/Stellarium $out/bin/stellarium
  '';

  preFixup = ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  doInstallCheck = true;
  # The unit tests and `stellarium --version` need a Qt platform, but the sandbox has no display.
  env.QT_QPA_PLATFORM = "offscreen";
  versionCheckKeepEnvironment = "HOME QT_QPA_PLATFORM";

  passthru.updateScript = gitUpdater { rev-prefix = "v"; };

  meta = {
    description = "Free open-source planetarium";
    mainProgram = "stellarium";
    homepage = "https://stellarium.org/";
    changelog = "https://github.com/Stellarium/stellarium/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ kilianar ];
    broken = stdenv.hostPlatform.isDarwin;
  };
})
