{
  lib,
  stdenv,
  fetchFromGitHub,
  qt5,
}:

stdenv.mkDerivation {
  pname = "texassolver";
  version = "0.2.0-unstable-2026-11-06";

  src = fetchFromGitHub {
    owner = "bupticybee";
    repo = "TexasSolver";
    rev = "00f4f16d1c11af53d3b32d04f27432616d50cdde";
    hash = "sha256-+YlVRnbp8METXEdH50+9CW3lGwjb31IJLRkq19hsMJE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    qt5.qmake
    qt5.wrapQtAppsHook
  ];

  buildInputs = [ qt5.qtbase ];

  installPhase = ''
    runHook preInstall

    install -Dm755 TexasSolverGui -t "$out/bin"
    install -Dm644 resources/desktop/TexasSolverGui.desktop -t "$out/share/applications"
    install -Dm644 imgs/texassolver_logo.png -t "$out/share/icons/hicolor/128x128/apps"

    runHook postInstall
  '';

  meta = {
    description = "Graphical game theory optimal solver for Texas Hold'em and short deck poker";
    homepage = "https://github.com/bupticybee/TexasSolver";
    license = lib.licenses.agpl3Only;
    maintainers = [ lib.maintainers.thomasmurph ];
    mainProgram = "TexasSolverGui";
    platforms = lib.platforms.linux;
  };
}
