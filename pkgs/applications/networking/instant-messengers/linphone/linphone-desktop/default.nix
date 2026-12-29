{
  bc-ispell,
  bc-soci,
  bctoolbox,
  belcard,
  cacert,
  belle-sip,
  belr,
  boost,
  cmake,
  doxygen,
  fetchFromGitHub,
  lib,
  liblinphone,
  lime,
  linphoneSdkVersion,
  mediastreamer2,
  minizip-ng,
  msopenh264,
  python3,
  python3Packages,
  qt6Packages,
  stdenv,
  symlinkJoin,
  xercesc,
  zxing-cpp,
  wrapGAppsHook3,
}:
let
  grammars = symlinkJoin {
    name = "belr-grammars";
    paths =
      let
        grammarPackages = [
          belle-sip
          belcard
          liblinphone
        ];
      in
      map (e: "${e}/share/belr/grammars") grammarPackages;
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "linphone-desktop";
  version = "6.2.4";

  src = fetchFromGitHub {
    owner = "BelledonneCommunications";
    repo = "linphone-desktop";
    tag = finalAttrs.version;
    hash = "sha256-cWwnMmrLsN0R7hxwhuIosuSeIZL9vi68F/5ImwObuDM=";
  };

  patches = [
    ./do-not-override-install-prefix.patch
    ./do-not-manually-compute-sdk-version.patch
    ./always-install-desktop-files.patch
    ./use-absolute-resource-paths.patch
    # Linphone creates a broken desktop file.
    # See: https://github.com/NixOS/nixpkgs/issues/551204
    ./no-user-desktop-file.patch

    # .mkv recordings are broken in NixOS and other distros (see
    # https://github.com/NixOS/nixpkgs/issues/219551), and simply changing the
    # file extension is enough to affect the chosen codec (wav makes more
    # sense for audio recordings anyway)
    ./record-in-wav-format.patch
  ];

  buildInputs = [
    # Made by BC
    bctoolbox
    belle-sip
    belr
    liblinphone
    mediastreamer2
    msopenh264
    lime
    bc-soci
    bc-ispell

    xercesc
    minizip-ng
    qt6Packages.qtbase
    qt6Packages.qtnetworkauth
    qt6Packages.qtkeychain
    zxing-cpp
    boost
    cacert

    python3Packages.pystache
    python3Packages.six
  ];

  nativeBuildInputs = [
    cmake
    qt6Packages.qttools
    qt6Packages.wrapQtAppsHook
    python3
    doxygen
    wrapGAppsHook3
  ];

  dontWrapGApps = true;

  cmakeFlags = [
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
    "-DBUILD_SHARED_LIBS=ON"
    "-DMINIZIP_INCLUDE_DIRS=${minizip-ng}/include"
    "-DMINIZIP_LIBRARIES=minizip"

    # RPATH of binary /nix/store/.../bin/... contains a forbidden reference to /build/
    "-DCMAKE_SKIP_BUILD_RPATH=ON"

    "-DCMAKE_INSTALL_BINDIR=bin"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DLINPHONEAPP_VERSION=${finalAttrs.version}"
    "-DLINPHONE_QT_ONLY=ON"
    "-DLINPHONEAPP_INSTALL_PREFIX=${placeholder "out"}"
    "-DLINPHONE_QML_DIR=${placeholder "out"}/${qt6Packages.qtbase.qtQmlPrefix}/ui"
    "-DLINPHONESDK_VERSION=${linphoneSdkVersion}"

    # normally set by the custom find modules, which we have disabled
    "-DLibLinphone_TARGET=liblinphone"
    "-DLinphoneCxx_TARGET=liblinphone++"
    "-DISpell_SOURCE_DIR=${bc-ispell.src}"

    # used in Linphone's CMakeLists.txt
    "-DLINPHONEAPP_VERSION=${finalAttrs.version}"

    # Disable update check
    "-DENABLE_UPDATE_CHECK=OFF"
  ];

  # error: invalid conversion from 'int' to 'const char*'
  env.NIX_CFLAGS_COMPILE = "-fpermissive";

  preConfigure = ''
    # custom "find" modules are causing issues during build,
    # as they are blinding cmake to nix dependencies
    rm -rf cmake/Modules
  '';

  preInstall = ''
    mkdir -p $out/share/linphone
    mkdir -p $out/share/belr
  '';

  # In order to find mediastreamer plugins, mediastreamer package was patched to
  # support an environment variable pointing to the plugin directory.
  # It is quite likely that there are some other files still missing and
  # Linphone will randomly crash when it tries to access those files. Then,
  # those just need to be linked manually below.
  preFixup = ''
    qtWrapperArgs+=(
      "''${gappsWrapperArgs[@]}"
      --unset QML2_IMPORT_PATH
      # Widget styles without a matching QML module (e.g. adwaita) crash Linphone on startup.
      --unset QT_STYLE_OVERRIDE
      --set MEDIASTREAMER_PLUGINS_DIR $out/lib/mediastreamer/plugins
    )
  '';

  postInstall = ''
    mkdir -p $out/lib/mediastreamer/plugins
    ln -s ${msopenh264}/lib/mediastreamer/plugins/* $out/lib/mediastreamer/plugins/
    ln -s ${mediastreamer2}/lib/mediastreamer/plugins/* $out/lib/mediastreamer/plugins/
    ln -s ${grammars} $out/share/belr/grammars

    # linphone looks for the TLS root CA bundle at `<dataResourcesDir>/rootca.pem`
    # (with `<dataResourcesDir>` made absolute by `use-absolute-resource-paths.patch`).
    # Provide nixpkgs' cacert bundle there instead of shipping the stale one
    # bundled with linphone-sdk.
    ln -s ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/linphone/rootca.pem

    mkdir -p $out/share/sounds/linphone/
    ln -s ${liblinphone}/share/sounds/linphone/rings $out/share/sounds/linphone/rings
  '';

  meta = {
    homepage = "https://www.linphone.org/";
    description = "Open source SIP phone for voice/video calls and instant messaging";
    mainProgram = "linphone";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      jluttine
      naxdy
    ];
  };
})
