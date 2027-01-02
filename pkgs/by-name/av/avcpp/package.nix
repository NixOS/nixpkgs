{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  ffmpeg,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "avcpp";
  version = "3.2.1";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "h4tr3d";
    repo = "avcpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cv0PaUfMV9NQyY6i8lngy5TMVxJrgEqV7UIhOeRUBbc=";
  };

  postPatch = ''
    # CMAKE_INSTALL_LIBDIR is absolute in nixpkgs, so the prefix would be added twice
    substituteInPlace src/CMakeLists.txt \
      --replace-fail '"''${CMAKE_INSTALL_PREFIX}/''${CMAKE_INSTALL_LIBDIR}/cmake/avcpp"' '"''${CMAKE_INSTALL_LIBDIR}/cmake/avcpp"'

    # The template uses variables that the build never sets
    substituteInPlace src/avcpp/libavcpp.pc.in \
      --replace-fail 'libdir=''${prefix}/@LIB_INSTALL_DIR@' 'libdir=@CMAKE_INSTALL_FULL_LIBDIR@' \
      --replace-fail 'includedir=''${prefix}/@INC_INSTALL_DIR@' 'includedir=@CMAKE_INSTALL_FULL_INCLUDEDIR@'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  # The headers include FFmpeg's, and libavcpp.pc requires its libraries
  propagatedBuildInputs = [ ffmpeg ];

  cmakeFlags = [
    (lib.cmakeBool "AV_BUILD_EXAMPLES" false)
    (lib.cmakeBool "AV_ENABLE_SHARED" true)
    (lib.cmakeBool "AV_ENABLE_STATIC" false)
    # The tests download Catch2 and sample media at build time
    (lib.cmakeBool "AVCPP_ENABLE_TESTS" false)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "C++ wrapper for FFmpeg";
    homepage = "https://github.com/h4tr3d/avcpp";
    changelog = "https://github.com/h4tr3d/avcpp/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      lgpl21Only
      bsd3
    ];
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.unix;
  };
})
