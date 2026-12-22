{
  lib,
  stdenv,
  fetchFromGitHub,
  bison,
  flex,
  meson,
  ninja,
  pkg-config,
  SDL2,
  cglm,
  chibi,
  ffmpeg-headless,
  freetype,
  glew,
  libffi,
  libjpeg,
  libpng,
  libsndfile,
  libwebp,
  readline,
  zlib,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xsystem4";
  version = "1.0.0-unstable-2026-12-17";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "nunuhara";
    repo = "xsystem4";
    rev = "65427de689f7df33538abe172b453dd1874a3851";
    fetchSubmodules = true;
    hash = "sha256-Ab3qxWjzu2H2/eZLqJTP2QW9HfLxA55iMwwyhKMOvfY=";
  };

  postPatch = ''
    substituteInPlace src/version.h.in \
      --replace-fail "@VCS_TAG@" "${finalAttrs.version}"
  '';

  nativeBuildInputs = [
    bison
    flex
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    SDL2
    cglm
    chibi
    ffmpeg-headless
    freetype
    glew
    libffi
    libjpeg
    libpng
    libsndfile
    libwebp
    readline
    zlib
  ];

  # Report game errors in a message box instead of the debugger
  mesonBuildType = "release";

  mesonFlags = [
    (lib.mesonEnable "opengles" false)
  ];

  # Don't install the static libsys4 library
  mesonInstallFlags = [ "--skip-subprojects" ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];
  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  checkPhase = ''
    runHook preCheck

    src/xsystem4 ../test/Run/test.ain

    runHook postCheck
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # Ignore the "nightly" and "alpha-*" tags
  passthru.updateScript = unstableGitUpdater { tagFormat = "[0-9]*"; };

  meta = {
    description = "Implementation of AliceSoft's System 4 game engine";
    homepage = "https://github.com/nunuhara/xsystem4";
    license = with lib.licenses; [
      gpl2Plus
      ofl # HanaMinA.ttf
      bsd3 # VL-Gothic-Regular.ttf
    ];
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "xsystem4";
    platforms = lib.platforms.unix;
  };
})
