{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,

  # nativeBuildInputs
  cmake,
  pkg-config,
  gitMinimal,

  # buildInputs
  boost,
  curl,
  libdrm,
  libsystemtap,
  libuuid,
  libxml2,
  ncurses,
  ocl-icd,
  opencl-headers,
  openssl,
  protobuf,
  rapidjson,
  systemd,
  yaml-cpp,

  # nativeInstallCheckInputs
  pkgConfigCheckHook,
  versionCheckHook,

  # passthru
  callPackage,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xrt";
  # nixpkgs-update: no auto update
  # updated together with xrt-plugin-amdxdna, which reuses this version as its source tag
  version = "2.21.75";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Xilinx";
    repo = "XRT";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-sujiSRZuIelhvUew7yeCfApAmp/Pf2+F38KO9cxI2HE=";
  };

  patches = [
    # Allow passing the distribution (LINUX_FLAVOR) instead of reading /etc/os-release
    (fetchpatch2 {
      name = "allow-overriding-linux-flavor.patch";
      url = "https://github.com/Xilinx/XRT/commit/77d7a16ae16c5067a81b9a635e159d81052155f6.patch?full_index=1";
      hash = "sha256-IuXV1l+FeIUT9ofPTmXrK4Cyd4TIfGjdVOGkluCOh5g=";
    })
    # Reproducible builds: take the build date from SOURCE_DATE_EPOCH instead of `date -R`
    (fetchpatch2 {
      name = "use-cmake-timestamp.patch";
      url = "https://github.com/Xilinx/XRT/commit/ce7173e9d55304b9fcc7d0f62e09d9ea702b8797.patch?full_index=1";
      hash = "sha256-sH3NBE/juEAxASDoo9C9w4hJO9ko+IpETU2thlx64hI=";
    })
    # Add the XRT_ENABLE_DKMS option, to not install the Alveo kernel driver sources
    (fetchpatch2 {
      name = "cmake-option-to-disable-dkms.patch";
      url = "https://github.com/Xilinx/XRT/commit/c2fbc98810850f22c78e3a90ab2c3c2910d55898.patch?full_index=1";
      hash = "sha256-oVAR0nRL7n/eW+VfD8LEwTe7baacCNsZNnZCgVZ3JL0=";
    })
    # Add the XRT_INSTALL_STATIC_LIBRARY option, to not install the static libraries
    (fetchpatch2 {
      name = "cmake-option-to-disable-static-libraries.patch";
      url = "https://github.com/Xilinx/XRT/commit/811d73a6835616bb47923740fd5dca1dc46a8ed2.patch?full_index=1";
      hash = "sha256-gitXEUVQshbcu5a9LcF9DESiWa5uh/jJGxOvkf73np4=";
    })
    # Reproducible builds: drop the build date from the aiebu version info.
    # Backport of Xilinx/aiebu 0996b40 to the aiebu version bundled with this XRT release.
    ./aiebu-remove-build-version-date.patch
  ];

  # The aiebu utilities are linked with `-static`, which would require a static glibc, boost and
  # libstdc++. Upstream already gates that on AIEBU_UPSTREAM ("upstreaming does not allow
  # statically linked executables"), but ties it to a full XRT_UPSTREAM build, which drops the
  # XDP profiling plugins. Just turn it on.
  postPatch = ''
    substituteInPlace src/runtime_src/core/common/CMakeLists.txt \
      --replace-fail \
        'set(AIEBU_UPSTREAM ''${XRT_UPSTREAM})' \
        'set(AIEBU_UPSTREAM 1)'
  ''
  # A handful of install destinations are hardcoded to absolute FHS paths, which CMake then
  # installs *below* the prefix (`$out/nix/store/...-xrt/etc/OpenCL`). Make them relative so
  # that they land where they belong.
  + ''
    substituteInPlace src/CMake/icd.cmake \
      --replace-fail \
        '"/etc/OpenCL/vendors"' \
        '"etc/OpenCL/vendors"'

    substituteInPlace \
        src/runtime_src/core/tools/xbflash2/CMakeLists.txt \
        src/runtime_src/core/pcie/tools/xbflash.qspi/CMakeLists.txt \
      --replace-fail \
        '"/usr/local/bin"' \
        '"bin"'
  ''
  # The emulation flow (which provides the `xrt_hwemu` target) is only built on x86_64, but the
  # XDP hw-emulation profiling plugins depend on `xrt_hwemu` unconditionally on Linux, breaking
  # CMake configuration on other platforms.
  # Drop them, mirroring the emulation gating in core/pcie/CMakeLists.txt.
  + lib.optionalString (!stdenv.hostPlatform.isx86_64) ''
    substituteInPlace src/runtime_src/xdp/profile/plugin/CMakeLists.txt \
      --replace-fail \
        "add_subdirectory(device_offload/hw_emu)" \
        ""

    substituteInPlace src/runtime_src/xdp/profile/plugin/pl_deadlock/CMakeLists.txt \
      --replace-fail \
        "if (NOT WIN32)" \
        'if (NOT WIN32 AND ''${CMAKE_SYSTEM_PROCESSOR} STREQUAL "x86_64")'
  '';

  nativeBuildInputs = [
    cmake
    gitMinimal
    pkg-config
  ];

  buildInputs = [
    boost
    curl
    libdrm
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

  cmakeDir = "../src";

  cmakeFlags = [
    # XRT derives its own install directories by appending CMAKE_INSTALL_*DIR to the prefix, so
    # the absolute values set by the cmake setup hook would install everything into `$out/$out`.
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    # abseil (pulled in through protobuf) requires C++20, but XRT defaults to C++17
    (lib.cmakeFeature "CMAKE_CXX_STANDARD" "20")
    (lib.cmakeFeature "LINUX_FLAVOR" "nixos")
    # The Alveo kernel modules (xocl, xclmgmt) are not packaged; do not install their DKMS sources
    (lib.cmakeBool "XRT_ENABLE_DKMS" false)
    (lib.cmakeBool "XRT_INSTALL_STATIC_LIBRARY" false)
    # XRT_VERSION_PATCH is reset by `project(xrt)`, so it has to be passed as XRT_BUILD_NUMBER.
    # Without it the libraries end up versioned 2.21.0 instead of 2.21.75.
    (lib.cmakeFeature "XRT_BUILD_NUMBER" (lib.versions.patch finalAttrs.version))
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    pkgConfigCheckHook
    versionCheckHook
  ];
  versionCheckProgram = "${placeholder "out"}/bin/unwrapped/xrt-smi";
  pkgConfigModules = [ "xrt" ];

  passthru = {
    # XRT with AMD XDNA NPU support (Ryzen AI)
    xdna = callPackage ./xdna.nix { xrt = finalAttrs.finalPackage; };
  };

  meta = {
    description = "Xilinx Runtime for FPGA/ACAP devices";
    homepage = "https://github.com/Xilinx/XRT";
    changelog = "https://github.com/Xilinx/XRT/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      anthonyroussel
      JohnMolotov
    ];
    platforms = lib.platforms.linux;
    inherit (finalAttrs) pkgConfigModules;
  };
})
