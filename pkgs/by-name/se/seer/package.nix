{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gdb,
  kdePackages,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "seer";
  version = "2.8.1";

  src = fetchFromGitHub {
    owner = "epasveer";
    repo = "seer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oaatu4Dm5U0BVPHFWeS4tvY7w6d6bk10Qu8UuHCjbOY=";
  };

  sourceRoot = "${finalAttrs.src.name}/src";

  patchPhase = ''
    substituteInPlace {SeerGdbConfigPage,SeerMainWindow,SeerGdbWidget}.cpp \
      --replace-fail "/usr/bin/gdb" "${gdb}/bin/gdb"
  '';

  buildInputs = with kdePackages; [
    qtbase
    qtcharts
    qtsvg
  ];
  nativeBuildInputs = [
    cmake
    kdePackages.wrapQtAppsHook
  ];

  cmakeFlags = [
    (lib.cmakeBool "CONFIG_SEER_INSTALL_ICONS" true)
  ];

  postInstall = ''
    install -Dm644 ../resources/seergdb.desktop -t $out/share/applications
  '';

  meta = {
    description = "Qt gui frontend for GDB";
    mainProgram = "seergdb";
    homepage = "https://github.com/epasveer/seer";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ foolnotion ];
  };
})
