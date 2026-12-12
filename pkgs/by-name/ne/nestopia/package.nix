{
  lib,
  stdenv,
  callPackage,
  fetchFromGitLab,
  cmake,
  libarchive,
  libepoxy,
  pkg-config,
  qt6,
  sdl3,
  speexdsp,
}:

let
  # Jolly Good API headers, only needed to build.
  jg = callPackage ./jg.nix { };

  # QTea frontend; it only supports building statically against one core.
  qtea = fetchFromGitLab {
    owner = "jgemu";
    repo = "qtea";
    tag = "0.1.2";
    hash = "sha256-gWvVjnTDfVH5Rsjtb4jca0p9iTllXJemrxJwi0zcagc=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nestopia";
  version = "2.0.0";

  src = fetchFromGitLab {
    owner = "jgemu";
    repo = "nestopia";
    tag = finalAttrs.version;
    hash = "sha256-ZttOR2UUl0Ht0e7q670k7gtf+2eUzNItXbEBzIccPpo=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    jg
    libarchive
    libepoxy
    qt6.qtbase
    sdl3
    speexdsp
  ];

  strictDeps = true;
  __structuredAttrs = true;

  postUnpack = ''
    cp -r ${qtea} $sourceRoot/qtea
  '';

  cmakeDir = "../qtea";

  preConfigure = ''
    # QTea links the core statically from its build directory.
    make -j$NIX_BUILD_CORES ENABLE_STATIC_JG=1 DISABLE_MODULE=1
    appendToVar cmakeFlags "-DQTEA_CORE_DIR=$PWD/nestopia"
  '';

  passthru = {
    inherit jg;
  };

  meta = {
    homepage = "http://0ldsk00l.ca/nestopia/";
    description = "Cross-platform Nestopia emulator core with a GUI";
    changelog = "https://gitlab.com/jgemu/nestopia/-/blob/${finalAttrs.version}/ChangeLog";
    license = with lib.licenses; [
      gpl2Plus
      bsd3 # QTea
    ];
    mainProgram = "nestopia";
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.linux;
  };
})
