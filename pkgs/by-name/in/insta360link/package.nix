{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  makeDesktopItem,
  fpc,

  withGui ? false,
  lazarus-qt6,
  libx11,
  qt6,
  qt6Packages,
}:

stdenv.mkDerivation {
  __structuredAttrs = true;

  pname = "insta360link";
  version = "0-unstable-2026.11.05";

  src = fetchFromGitHub {
    owner = "vrwallace";
    repo = "Insta360-Link-1-and-2-Controller-for-Linux";
    rev = "650a529389388c3e09ed909e900e607dcbd1c977";
    hash = "sha256-ha7iR3BCpxTeaPhgPxCHveRbJhVznWiasRGiWWf/Zhc=";
  };
  patches = lib.optionals withGui [
    # https://github.com/vrwallace/Insta360-Link-1-and-2-Controller-for-Linux/pull/5
    (fetchpatch {
      name = "qt6-support";
      url = "https://github.com/vrwallace/Insta360-Link-1-and-2-Controller-for-Linux/commit/66208b9eb9b1a147f9d4cea65b25de199e126be3.patch";
      hash = "sha256-1fXLX1uWQ6a8I66D6JaXSZ32nYcy3x8Qdlas8EsxSME=";
    })
  ];

  strictDeps = true;
  nativeBuildInputs = [
    fpc
  ]
  ++ lib.optionals withGui [
    lazarus-qt6
    qt6.wrapQtAppsHook
  ];
  buildInputs = lib.optionals withGui [
    libx11
    qt6.qtbase
    qt6.qtwayland
    qt6Packages.libqtpas
  ];
  env = lib.optionalAttrs withGui {
    NIX_LDFLAGS = toString [
      "-lQt6Pas"
      "-lX11"
    ];
  };

  buildPhase = ''
    fpc -Mobjfpc -Sh -gl linkctl.pas
    ${lib.optionalString withGui ''
      export HOME=$(mktemp -d)
      lazbuild --lazarusdir=${lazarus-qt6}/share/lazarus \
        --build-mode=Release --widgetset=qt6 insta360linkgui.lpi
    ''}
  '';
  installPhase = ''
    mkdir -p $out/bin
    mv linkctl $out/bin
    ${lib.optionalString withGui ''
      mv insta360linkgui $out/bin
    ''}

    ${lib.optionalString withGui ''
      mkdir -p $out/share/applications
      ln -s ${
        makeDesktopItem {
          name = "insta360link";
          exec = "insta360linkgui";
          icon = "camera-web";
          desktopName = "Insta360 Link Controller";
          categories = [
            "AudioVideo"
            "Recorder"
          ];
        }
      }/share/applications/* $out/share/applications
    ''}

    mkdir -p $out/etc/udev/rules.d
    mv 99-insta360-link.rules $out/etc/udev/rules.d
  '';

  meta = {
    homepage = "https://github.com/vrwallace/Insta360-Link-1-and-2-Controller-for-Linux";
    description = "Insta360 Link 1 and 2 Controller for Linux";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kip93 ];
    platforms = lib.platforms.linux;
    mainProgram = if withGui then "insta360linkgui" else "linkctl";
  };
}
