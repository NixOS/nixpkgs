{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,

  # nativeBuildInputs
  cmake,
  gawk,
  gitMinimal,
  pkg-config,
  python3,

  xrt,
  boost,
  libdrm,
  libuuid,
  libelf,
  ocl-icd,
  opencl-headers,
  ncurses,
  libxml2,
  yaml-cpp,
  openssl,
  rapidjson,
  protobuf,
  systemd,
  libsystemtap,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xrt-plugin-amdxdna";
  # nixpkgs-update: no auto update
  # updated via the parent 'xrt' derivation
  inherit (xrt) version;

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "amd";
    repo = "xdna-driver";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-bBiI42bwap6O59MQdIylX7uz+fLUF75RTyNWTJfAFds=";
  };

  patches = [
    # `std::memory_order` is a scoped enum since C++20 (needed for abseil)
    (fetchpatch2 {
      name = "fix-compilation-errors-with-gcc-16.patch";
      url = "https://github.com/amd/xdna-driver/commit/72ac6dab9f283d9000ae140fc41908fa3393bc21.patch?full_index=1";
      hash = "sha256-mXxKNY2miHMDcF4ouCIDFB9claBHhrxcio+8huPFgys=";
    })
    # Allow passing the distribution (LINUX_FLAVOR) to the bundled XRT instead of reading
    # /etc/os-release
    (fetchpatch2 {
      name = "xrt-allow-overriding-linux-flavor.patch";
      url = "https://github.com/Xilinx/XRT/commit/77d7a16ae16c5067a81b9a635e159d81052155f6.patch?full_index=1";
      stripLen = 1;
      extraPrefix = "xrt/";
      hash = "sha256-mA2G0xHUG9LO+RZ8q2hCfFv53eJVRRwwYOdkavD7AvU=";
    })
  ];

  # XDNA_BIN_DIR holds a second copy of the built libraries "for quick testing" at an absolute
  # path, which CMake installs below the prefix. Point it at the prefix itself instead.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail \
        'set(XDNA_BIN_DIR      /bins)' \
        'set(XDNA_BIN_DIR      .)'
  '';

  nativeBuildInputs = [
    cmake
    gawk
    gitMinimal
    pkg-config
    python3
  ];

  buildInputs = [
    boost
    libdrm
    libelf
    libsystemtap
    libuuid
    libxml2
    ncurses
    ocl-icd
    opencl-headers
    openssl
    protobuf
    rapidjson
    systemd
    yaml-cpp
  ];

  cmakeFlags = [
    # The bundled XRT derives its own install directories by appending CMAKE_INSTALL_*DIR to the
    # prefix, so the absolute values set by the cmake setup hook would install into `$out/$out`.
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeFeature "LINUX_FLAVOR" "nixos")
    (lib.cmakeBool "SKIP_KMOD" true)
    # Keep the soname of the bundled XRT libraries in sync with the xrt package
    (lib.cmakeFeature "XRT_BUILD_NUMBER" (lib.versions.patch finalAttrs.version))
  ];

  meta = {
    description = "AMD XDNA driver userspace plugin for XRT";
    homepage = "https://github.com/amd/xdna-driver";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      anthonyroussel
      GaetanLepage
      JohnMolotov
    ];
    platforms = lib.platforms.linux;
  };
})
