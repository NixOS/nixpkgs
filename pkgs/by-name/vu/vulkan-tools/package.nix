{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  python3,
  glslang,
  libffi,
  libx11,
  libxau,
  libxcb,
  libxdmcp,
  libxrandr,
  vulkan-headers,
  vulkan-loader,
  vulkan-volk,
  wayland,
  wayland-protocols,
  wayland-scanner,
  moltenvk,
}:

let
  libraryPath = lib.strings.makeLibraryPath [ vulkan-loader ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "vulkan-tools";
  version = "1.4.363.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "Vulkan-Tools";
    tag = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-N0N4ORT1gNe3SWu28498j/UzACBxgkVujTADhegBWIs=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  patches = [
    # https://github.com/KhronosGroup/Vulkan-Tools/pull/1304
    ./wayland-scanner-find-program.patch
    # https://github.com/KhronosGroup/Vulkan-Tools/pull/1305
    ./wayland-xml-from-scanner.patch
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
    wayland-scanner
  ];

  buildInputs = [
    glslang
    vulkan-headers
    vulkan-loader
    vulkan-volk
    wayland-scanner
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    libffi
    libx11
    libxau
    libxcb
    libxdmcp
    libxrandr
    wayland
    wayland-protocols
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    moltenvk
    moltenvk.dev
  ];

  dontPatchELF = true;

  cmakeFlags = [
    # Don't build the mock ICD as it may get used instead of other drivers, if installed
    (lib.cmakeBool "BUILD_ICD" false)
    # vulkaninfo loads libvulkan using dlopen, so we have to add it manually to RPATH
    (lib.cmakeFeature "CMAKE_INSTALL_RPATH" libraryPath)
    (lib.cmakeFeature "GLSLANG_INSTALL_DIR" "${glslang}")
    # Hide dev warnings that are useless for packaging
    "-Wno-dev"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "MOLTENVK_REPO_ROOT" "${moltenvk}/share/vulkan/icd.d")
    # Don’t build the cube demo because it requires `ibtool`, which is not available in nixpkgs.
    (lib.cmakeBool "BUILD_CUBE" false)
  ];

  meta = {
    description = "Khronos official Vulkan Tools and Utilities";
    longDescription = ''
      This project provides Vulkan tools and utilities that can assist
      development by enabling developers to verify their applications correct
      use of the Vulkan API.
    '';
    homepage = "https://github.com/KhronosGroup/Vulkan-Tools";
    changelog = "https://github.com/KhronosGroup/Vulkan-Tools/releases/tag/${finalAttrs.src.tag}";
    platforms = lib.platforms.unix;
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.ralith ];
  };
})
