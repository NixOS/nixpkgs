{
  stdenv,
  lib,
  fetchFromGitHub,
  nix-update-script,
  cmake,
  pkg-config,
  alsa-lib,
  fontconfig,
  freetype,
  libjack2,
  lv2,
  libGL,
  libx11,
  libxcursor,
  libxext,
  libxinerama,
  libxrandr,
  luajit,

  buildVST3 ? true,
  buildLV2 ? true,
  buildCLAP ? true,
  buildStandalone ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "surge-xt";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "surge-synthesizer";
    repo = "surge";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-GKLsEdFmX8UfMTIYxjkLxvgWYozof5y8dNmN/M0QkxQ=";
  };

  postPatch = ''
    # see https://github.com/NixOS/nixpkgs/pull/149487#issuecomment-991747333
    export XDG_DOCUMENTS_DIR=$(mktemp -d)

    substituteInPlace libs/luajitlib/CMakeLists.txt \
        --replace-fail \
        'set(LUAJIT_INCLUDE_DIR "''${CMAKE_CURRENT_BINARY_DIR}/LuaJIT/include")' \
        'set(LUAJIT_INCLUDE_DIR "${luajit}/include/luajit-2.1")' \
        --replace-fail \
        'set(LUAJIT_LIBRARY "''${LUAJIT_BUILD_DIR}/bin/libluajit.a")' \
        'set(LUAJIT_LIBRARY "${luajit}/lib/libluajit-5.1.so")'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    alsa-lib
    fontconfig
    freetype
    libjack2
    libGL
    libx11
    libxcursor
    libxext
    libxinerama
    libxrandr
    luajit
  ]
  ++ lib.optionals buildLV2 [ lv2 ];

  enableParallelBuilding = true;

  cmakeFlags = [
    (lib.cmakeBool "SURGE_SKIP_STANDALONE" (!buildStandalone))
    (lib.cmakeBool "SURGE_SKIP_VST3" (!buildVST3))
    (lib.cmakeBool "SURGE_BUILD_LV2" buildLV2)
    (lib.cmakeBool "SURGE_BUILD_CLAP" buildCLAP)
  ];

  # JUCE dlopen's these at runtime, crashes without them
  env.NIX_LDFLAGS = toString [
    "-lX11"
    "-lXext"
    "-lXcursor"
    "-lXinerama"
    "-lXrandr"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--use-github-releases" ];
  };

  meta = {
    description = "LV2, VST3 & CLAP synthesizer plug-in (previously released as Vember Audio Surge)";
    homepage = "https://surge-synthesizer.github.io";
    license = lib.licenses.gpl3;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [
      magnetophon
      mrtnvgr
    ];
  };
})
