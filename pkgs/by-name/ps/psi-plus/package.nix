{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  kdePackages,
  libxscrnsaver,
  hunspell,
  usrsctp,
  openssl,
  http-parser,
  libomemo-c,
  protobufc,

  # Compatibility with Psi+ 1.x overrides
  chatType ? null,
  voiceMessagesSupport ? true,

  enablePlugins ? true,

  # Audio/video calls
  enablePsiMedia ? false,
  gst_all_1,
  srtp,
}:

assert lib.assertMsg (isNull chatType)
  "psi-plus: chatType option is no longer supported since Psi v2";

assert lib.assertMsg voiceMessagesSupport (
  "psi-plus: voiceMessagesSupport = false is no longer supported since Psi v2. "
  + "Voice message support is always built in."
);

assert enablePsiMedia -> enablePlugins;

stdenv.mkDerivation rec {
  pname = "psi-plus";
  version = "2.1.47";

  src = fetchFromGitHub {
    owner = "psi-plus";
    repo = "psi-plus-snapshots";
    tag = version;
    hash = "sha256-1eljnm+1Xuh1ElWv4Voy5YOk/AjYAnFomiFyjW+Jehs=";
  };

  # Prevent Qt from cluttering the build log with UTF-8 locale warnings.
  env.LC_ALL = "C.UTF-8";

  cmakeFlags = [
    # Bundled QCA prepends its own installation prefix to these paths.
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
    "-DCMAKE_INSTALL_LIBDIR=lib"

    (lib.cmakeBool "ENABLE_PLUGINS" enablePlugins)
    (lib.cmakeBool "BUILD_PSIMEDIA" enablePsiMedia)
    (lib.cmakeBool "USE_QT6" true)
    # Psi+ requires QCA 3 from the psi-im fork:
    # https://github.com/psi-im/qca
    (lib.cmakeBool "IRIS_BUNDLED_QCA" true)
    (lib.cmakeBool "IRIS_BUNDLED_OMEMO_C" false)
  ]
  ++ lib.optionals enablePsiMedia [
    (lib.cmakeBool "PSIMEDIA_ENABLE_SRTP" true)
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.qttools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtimageformats
    qt6.qtmultimedia
    kdePackages.qtkeychain
    libxscrnsaver
    hunspell
    usrsctp
    openssl # Required by bundled QCA3
    http-parser
    libomemo-c
    protobufc # Required by libomemo-c
  ]
  ++ lib.optionals enablePsiMedia [
    srtp
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
  ];

  preFixup = lib.optionalString enablePsiMedia ''
    qtWrapperArgs+=(
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "$GST_PLUGIN_SYSTEM_PATH_1_0"
    )
  '';

  meta = {
    homepage = "https://github.com/psi-plus/psi-plus-snapshots";
    description = "XMPP (Jabber) client based on Qt6";
    mainProgram = "psi-plus";
    maintainers = with lib.maintainers; [
      unclechu
    ];
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
}
