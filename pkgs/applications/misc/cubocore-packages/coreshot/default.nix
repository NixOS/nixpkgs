{
  lib,
  stdenv,
  fetchFromGitLab,
  qt6,
  cmake,
  ninja,
  libcprime,
  libcsys,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "coreshot";
  version = "5.0.1";

  src = fetchFromGitLab {
    owner = "cubocore/coreapps";
    repo = "coreshot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4cXrW2feaN7N1Vrbj3NliYkyGRbzyVnZzsYTNrKb61c=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    libcprime
    libcsys
  ];

  meta = {
    description = "Screen capture utility from the C Suite";
    mainProgram = "coreshot";
    homepage = "https://gitlab.com/cubocore/coreapps/coreshot";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
