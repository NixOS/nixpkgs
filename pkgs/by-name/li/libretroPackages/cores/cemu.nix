{
  lib,
  boost,
  cmake,
  curl,
  fetchFromGitHub,
  fmt,
  glm,
  glslang,
  libGL,
  libpng,
  libusb1,
  libx11,
  libxcb,
  libxrender,
  libzip,
  mkLibretroCore,
  moltenvk,
  nasm,
  openssl,
  pkg-config,
  pugixml,
  rapidjson,
  spirv-tools,
  stdenv,
  zstd,
}:
mkLibretroCore (finalAttrs: {
  core = "cemu";
  version = "0-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "WizzardSK";
    repo = "cemu-libretro";
    rev = "36993c08bc45b10f6b09147a55e6259024c95085";
    hash = "sha256-FY81H3lFCn5iFJDdvKMEkqT4PLwfUThEnoUNSuVi8ws=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    nasm
    pkg-config
  ];

  extraBuildInputs = [
    boost
    curl
    fmt
    glm
    glslang
    libpng
    libusb1
    libzip
    openssl
    pugixml
    rapidjson
    spirv-tools
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libx11
    libxcb
    libxrender
  ];

  makefile = "Makefile";

  postPatch = ''
    # The commit is shown in the log
    substituteInPlace CMakeLists.txt \
      --replace-fail 'EMULATOR_HASH=''${GIT_HASH}' "EMULATOR_HASH=${finalAttrs.src.rev}"

    # Use the bundled game profiles and fonts
    substituteInPlace src/libretro/CemuLibretro.cpp \
      --replace-fail "sysPath,             // data path" '"${placeholder "out"}/share/cemu",'
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/Cafe/HW/Latte/Renderer/Vulkan/VulkanAPI.cpp \
      --replace-fail "libMoltenVK.dylib" "${moltenvk}/lib/libMoltenVK.dylib"

    # LTO needs LLVM's ar, which is not available under the name CMake looks for
    substituteInPlace CMakeLists.txt \
      --replace-fail "set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE ON)" ""
  '';

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_VCPKG" false)
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    # Only used by the standalone emulator
    (lib.cmakeBool "ENABLE_WAYLAND" false)
  ];

  postBuild = "cd ../bin";

  postInstall = ''
    mkdir -p $out/share/cemu
    cp -r gameProfiles resources $out/share/cemu
  '';

  meta = {
    description = "Port of Cemu to libretro";
    homepage = "https://github.com/WizzardSK/cemu-libretro";
    license = with lib.licenses; [
      mpl20
      # graphic packs
      cc0
      # fonts
      ofl
    ];
  };
})
