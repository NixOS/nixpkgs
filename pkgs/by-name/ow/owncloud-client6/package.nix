{
  lib,
  stdenv,
  fetchpatch,
  fetchFromGitHub,
  nix-update-script,
  qt6Packages,
  # nativeBuildInputs
  pkg-config,
  cmake,
  kdePackages,
  # buildInputs
  sqlite,
  libsecret,
  libre-graph-api-cpp-qt-client,
  kdsingleapplication,
  ## darwin only
  libinotify-kqueue,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "owncloud-client";
  version = "6.0.3";

  src = fetchFromGitHub {
    owner = "owncloud";
    repo = "client";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RNa3i+Qf/cPE+TvYFt5FjbQcHgep3z/XBzno/EyJ3EQ==";
  };
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    cmake
    qt6Packages.wrapQtAppsHook
  ];

  buildInputs = [
    kdePackages.extra-cmake-modules
    qt6Packages.qttools
    sqlite
    libsecret
    qt6Packages.qtbase
    qt6Packages.qtsvg # Needed for the systray icon
    qt6Packages.qtkeychain
    libre-graph-api-cpp-qt-client
    kdsingleapplication
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libinotify-kqueue
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v(6\\..*)"
    ];
  };

  meta = {
    description = "Desktop sync client for ownCloud (version 6, last to support ownCloud Classic servers)";
    longDescription = ''
      Desktop client to synchronise files with an ownCloud server.

      This package tracks the 6.x series. From version 7, the client
      only supports ownCloud Infinite Scale (oCIS); version 6 is the
      last series that works with ownCloud Classic (10.x) servers.
      Use pkgs.owncloud-client if you only connect to oCIS.
    '';
    homepage = "https://owncloud.org";
    changelog = "https://github.com/owncloud/client/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ hellwolf ];
    mainProgram = "owncloud";
    platforms = lib.platforms.unix;
  };
})
