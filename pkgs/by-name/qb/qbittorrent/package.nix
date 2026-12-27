{
  boost,
  cmake,
  dbus,
  fetchFromGitHub,
  guiSupport ? true,
  lib,
  libtorrent-rasterbar,
  makeWrapper,
  nix-update-script,
  openssl,
  pkg-config,
  python3,
  qt6,
  stdenv,
  trackerSearch ? true,
  webuiSupport ? true,
  wrapGAppsHook3,
  zlib,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qbittorrent" + lib.optionalString (!guiSupport) "-nox";
  version = "5.3.1";

  src = fetchFromGitHub {
    owner = "qbittorrent";
    repo = "qBittorrent";
    rev = "release-${finalAttrs.version}";
    hash = "sha256-43NoIGRffMymytIKMy1xnd4KY7vPf0BjmnTSXwBPtuY=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.qttools
  ]
  ++ lib.optional guiSupport wrapGAppsHook3
  ++ (if guiSupport || !stdenv.hostPlatform.isLinux then [ qt6.wrapQtAppsHook ] else [ makeWrapper ]);

  buildInputs = [
    boost
    libtorrent-rasterbar
    openssl
    qt6.qtbase
    zlib
  ]
  ++ lib.optional guiSupport qt6.qtsvg
  ++ lib.optionals guiSupport [ dbus ]
  ++ lib.optionals (guiSupport && stdenv.hostPlatform.isLinux) [ qt6.qtwayland ]
  ++ lib.optionals trackerSearch [ python3 ];

  cmakeFlags = [
    "-DVERBOSE_CONFIGURE=ON"
  ]
  ++ lib.optionals (!guiSupport) [
    "-DGUI=OFF"
    "-DSYSTEMD=ON"
    "-DSYSTEMD_SERVICES_INSTALL_DIR=${placeholder "out"}/lib/systemd/system"
  ]
  ++ lib.optionals (!webuiSupport) [ "-DWEBUI=OFF" ];

  qtWrapperArgs = lib.optionals (guiSupport && trackerSearch) [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ python3 ])
  ];

  dontWrapGApps = true;
  # Run the selected wrapper explicitly in postFixup below.
  dontWrapQtApps = true;

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    APP_NAME=qbittorrent${lib.optionalString (!guiSupport) "-nox"}
    mkdir -p $out/{Applications,bin}
    mv $out/$APP_NAME.app $out/Applications
    makeWrapper $out/{Applications/$APP_NAME.app/Contents/MacOS,bin}/$APP_NAME
  '';

  preFixup = lib.optionalString guiSupport ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  postFixup =
    if guiSupport || !stdenv.hostPlatform.isLinux then
      ''
        unset dontWrapQtApps
        wrapQtAppsHook
      ''
    else
      ''
        wrapProgram $out/bin/qbittorrent-nox \
          ${lib.escapeShellArgs (
            [
              "--set"
              "QT_PLUGIN_PATH"
              "${qt6.qtbase}/lib/qt-6/plugins"
            ]
            ++ lib.optionals trackerSearch [
              "--prefix"
              "PATH"
              ":"
              (lib.makeBinPath [ python3 ])
            ]
          )}
      '';

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--version-regex=release-(.*)" ]; };
    tests.testService = nixosTests.qbittorrent;
  };

  meta = {
    description = "Featureful free software BitTorrent client";
    homepage = "https://www.qbittorrent.org";
    changelog = "https://github.com/qbittorrent/qBittorrent/blob/release-${finalAttrs.version}/Changelog";
    license =
      with lib.licenses;
      AND [
        gpl2Plus # code
        gpl3Plus # assets
      ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      Anton-Latukha
      kashw2
      usovalx
    ];
    mainProgram = "qbittorrent" + lib.optionalString (!guiSupport) "-nox";
  };
})
