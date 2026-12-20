{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  qsp-legacy,
  oniguruma,
}:

stdenv.mkDerivation {
  pname = "qqsp";
  version = "1.9-unstable-2026-09-27";
  __structuredAttrs = true;
  strictDeps = true;

  # The original 1.9 release requires Qt 5 WebEngine. Use the Qt 6 port to
  # retain WebBox support using a WebEngine still available in Nixpkgs.
  src = fetchFromGitHub {
    owner = "yetanotherqubick";
    repo = "Qqsp";
    rev = "67aa5bc27479457fde1022ffee0de4b09bbb3e6b";
    hash = "sha256-pEt0WAll3srHyTZw/irY2FOd3GKzNeIOeTsMNZq4zJk=";
  };

  postPatch = ''
    substituteInPlace Qqsp.desktop \
      --replace-fail 'Exec=/usr/bin/Qqsp' 'Exec=Qqsp'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.qttools
    qt6.wrapQtAppsHook
  ];
  buildInputs = [
    oniguruma
    qsp-legacy
    qt6.qtbase
    qt6.qtmultimedia
    qt6.qtwebchannel
    qt6.qtwebengine
  ];

  doCheck = true;
  preCheck = ''
    export QT_QPA_PLATFORM=offscreen
  '';

  meta = {
    description = "Qt Quest Soft Player";
    homepage = "https://github.com/yetanotherqubick/Qqsp";
    license = lib.licenses.mit;
    mainProgram = "Qqsp";
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.JohnMolotov ];
  };
}
