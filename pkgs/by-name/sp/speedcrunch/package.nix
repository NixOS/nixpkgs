{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  libxcb,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "speedcrunch";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "heldercorreia";
    repo = "speedcrunch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Dc/qZaBjyAf15Pg57Nb5gDYTnfdi4hpJJCvDkKhbJhk=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qttools
    libxcb
  ];

  meta = {
    homepage = "https://speedcrunch.org";
    changelog = "https://github.com/heldercorreia/speedcrunch/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl2Plus;
    description = "High-precision scientific calculator";
    mainProgram = "speedcrunch";
    longDescription = ''
      SpeedCrunch is a high-precision scientific calculator.
      Among its distinctive features are a syntax-highlighted scrollable display,
      up to 50 decimal places of precision, complex number support, various
      numeric bases, unit conversions, intelligent automatic completion of functions
      and variables, integrated formula book, over 150 built-in scientific constants,
      fully keyboard-driven interface, over 80 built-in mathematical functions and
      support for user-defined functions.
    '';
    maintainers = with lib.maintainers; [
      j0hax
    ];
    inherit (qt6.qtbase.meta) platforms;
    broken = stdenv.hostPlatform.isDarwin;
  };
})
