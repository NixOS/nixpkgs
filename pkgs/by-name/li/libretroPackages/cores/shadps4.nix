{
  lib,
  boost,
  clangStdenv,
  cli11,
  cmake,
  fetchFromGitHub,
  ffmpeg,
  fmt,
  freetype,
  half,
  httplib,
  libpng,
  libuuid,
  magic-enum,
  minimp3,
  miniupnpc,
  miniz,
  mkLibretroCore,
  nlohmann_json,
  openal,
  pkg-config,
  pugixml,
  python3,
  robin-map,
  sdl3,
  stb,
  toml11,
  udev,
  vulkan-headers,
  vulkan-loader,
  vulkan-memory-allocator,
  xbyak,
  xxhash,
  zstd,
}:
mkLibretroCore.override { stdenv = clangStdenv; } (finalAttrs: {
  core = "shadps4";
  version = "0-unstable-2026-12-24";

  src = fetchFromGitHub {
    owner = "WizzardSK";
    repo = "shadps4-libretro";
    rev = "2f22d2064dde1a1fbf2f9359e55b852fd2daf3bc";
    hash = "sha256-RQBgI4nsXj3B462ok9r+nnjJPrce6+bWg4jOomdNUsQ=";

    # The other submodules are not needed or come from nixpkgs
    postCheckout = ''
      git -C "$out/externals" submodule update --init --recursive \
        ImGuiFileDialog \
        LibAtrac9 \
        aacdec/fdk-aac \
        abseil-cpp \
        glslang \
        hwinfo \
        imgui \
        libressl \
        libusb \
        protobuf \
        sirit \
        spdlog \
        tracy \
        zarchive \
        zydis
    '';
  };

  extraNativeBuildInputs = [
    cmake
    pkg-config
    python3
  ];

  extraBuildInputs = [
    boost
    cli11
    ffmpeg
    fmt
    freetype
    half
    httplib
    libpng
    libuuid
    magic-enum
    minimp3
    miniupnpc
    miniz
    nlohmann_json
    openal
    pugixml
    robin-map
    sdl3
    stb
    toml11
    udev
    vulkan-headers
    vulkan-memory-allocator
    xbyak
    xxhash
    zstd
  ];

  makefile = "Makefile";

  postPatch = ''
    substituteInPlace src/common/scm_rev.cpp.in \
      --replace-fail "@GIT_REV@" "${finalAttrs.src.rev}"

    # The system libraries use the shared C++ runtime
    substituteInPlace CMakeLists.txt \
      --replace-fail "target_link_options(shadps4 PRIVATE -static-libstdc++ -static-libgcc)" ""

    # The first start asks in a dialog what to do with old saves and waits for the
    # answer, behind the frontend's window. Without it, they are left as they are
    substituteInPlace src/core/user_manager.cpp \
      --replace-fail "SDL_ShowMessageBox(&msg_box, reinterpret_cast<s32*>(&user_choice));" ""

    # Same fixes as in the standalone emulator
    substituteInPlace src/core/libraries/np/np_handler/np_handler_profile.cpp \
      --replace-fail \
        "{{\"Authorization\", \"Bearer \" + token}}" \
        "httplib::Headers{{\"Authorization\", \"Bearer \" + token}}"
    substituteInPlace src/shader_recompiler/ir/opcodes.h \
      --replace-fail "Opcode::GroupAny)" "Opcode::Memtime)"
  '';

  env = {
    # magic-enum >= 0.10.0 takes enums with operator| and operator& as flags, which
    # breaks on named values with more than one bit
    NIX_CFLAGS_COMPILE = "-DMAGIC_ENUM_NO_AUTO_IS_FLAGS";
    # Some assembly files do not say that they work without an executable stack,
    # and glibc refuses to load a core that asks for one
    NIX_LDFLAGS = "-z,noexecstack";
  };

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_DISCORD_RPC" false)
    (lib.cmakeBool "ENABLE_SYSTEM_LIBRARIES" true)
    (lib.cmakeBool "ENABLE_UPDATER" false)
  ];

  # libvulkan.so.1 is loaded with dlopen
  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]} \
      $out/lib/retroarch/cores/shadps4_libretro.so
  '';

  meta = {
    description = "Port of shadPS4 to libretro";
    homepage = "https://github.com/WizzardSK/shadps4-libretro";
    license = lib.licenses.gpl2Plus;
    platforms = [ "x86_64-linux" ];
  };
})
