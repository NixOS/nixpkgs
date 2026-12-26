{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  feather-tk,
  freetype,
  glfw,
  imath,
  libGL,
  lunasvg,
  minizip-ng,
  nativefiledialog-extended,
  nlohmann_json,
  opencolorio,
  opentimelineio,
  plutovg,
  sdl3,
  tlrender,
  python3,
  wrapGAppsHook3,
  ffmpeg,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "djv";
  version = "3.8.0";

  src = fetchFromGitHub {
    owner = "grizzlypeak3d";
    repo = "djv";
    tag = finalAttrs.version;
    hash = "sha256-7yzt+d361SQhhgFdLs+G3xeeKlqA4HNAi3k0g0vuhBY=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
    wrapGAppsHook3
  ];

  buildInputs = [
    feather-tk
    ffmpeg
    freetype
    glfw
    imath
    tlrender
    libGL
    lunasvg
    minizip-ng
    nativefiledialog-extended
    nlohmann_json
    opencolorio
    opentimelineio
    plutovg
    sdl3
  ];

  cmakeFlags = [
    (lib.cmakeBool "DJV_TLRENDER_PACKAGE" true)
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'find_package(tlRender REQUIRED)' \
        'find_package(tlRender REQUIRED)
         find_package(ftk REQUIRED)'
  '';

  # GLFW requires a working X11 session.
  doCheck = false;

  meta = {
    description = "Professional review software for VFX, animation, and film production";
    homepage = "https://darbyjohnston.github.io/DJV/";
    platforms = with lib.platforms; linux ++ darwin;
    maintainers = with lib.maintainers; [
      blitz
      vuimuich
    ];
    license = lib.licenses.bsd3;
    mainProgram = "djv";
  };
})
