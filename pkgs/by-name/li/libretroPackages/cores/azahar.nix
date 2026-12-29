{
  lib,
  stdenv,
  boost192,
  cmake,
  cryptopp,
  dynarmic,
  enet,
  fetchFromGitHub,
  fmt,
  glslang,
  inih,
  mkLibretroCore,
  nix-update-script,
  nlohmann_json,
  oaknut,
  openssl,
  pkg-config,
  python3,
  robin-map,
  soundtouch,
  vulkan-headers,
  vulkan-loader,
  vulkan-memory-allocator,
  xbyak,
}:

let
  # Games crash on darwin without the ICL/libc++ 22 fix.
  # Drop when the default Boost is 1.92+
  # https://github.com/boostorg/icl/pull/54
  boost = boost192;
in
mkLibretroCore (finalAttrs: {
  core = "azahar";
  version = "2127.1.1";

  src = fetchFromGitHub {
    owner = "azahar-emu";
    repo = "azahar";
    tag = finalAttrs.version;
    postCheckout = ''
      git -C "$out/externals" submodule update --init \
        teakra zstd spirv-headers spirv-tools sirit xxHash faad2/faad2 \
        lodepng/lodepng dds-ktx nihstro microtar libretro-common/libretro-common \
        "$out/dist/compatibility_list"
      echo "${finalAttrs.version}" > "$out/GIT-TAG"
      git -C "$out" rev-parse HEAD > "$out/GIT-COMMIT"
    '';
    hash = "sha256-W71ZPsmIZOPx0LJRf/bdBiOTu51Xt7vxTdnHL9T6AVQ=";
  };

  extraNativeBuildInputs = [
    cmake
    pkg-config
    python3
  ];

  extraBuildInputs = [
    boost
    cryptopp
    (dynarmic.override { inherit boost; })
    enet
    fmt
    glslang
    inih
    nlohmann_json
    openssl
    robin-map
    soundtouch
    vulkan-headers
    vulkan-loader
    vulkan-memory-allocator
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [ xbyak ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [ oaknut ];

  makefile = "Makefile";

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_LIBRETRO" true)
    (lib.cmakeBool "ENABLE_TESTS" false)
    (lib.cmakeBool "USE_SYSTEM_LIBS" true)
    (lib.cmakeBool "DISABLE_SYSTEM_CPP_HTTPLIB" true)
    (lib.cmakeBool "DISABLE_SYSTEM_LODEPNG" true)
    (lib.cmakeBool "DISABLE_SYSTEM_SPIRV_HEADERS" true)
    # Needs zstd_seekable, which nixpkgs doesn't package
    (lib.cmakeBool "DISABLE_SYSTEM_ZSTD" true)
  ];

  postBuild = "cd bin/Release";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Azahar libretro core, a Nintendo 3DS emulator based on Citra";
    homepage = "https://github.com/azahar-emu/azahar";
    license = lib.licenses.gpl3Plus;
  };
})
