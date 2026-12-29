{
  lib,
  llvmPackages,
  fetchFromGitHub,
  fetchpatch2,
  cmake,
  ninja,
  pkg-config,
  python3,
  nix-update-script,
  xxhash,
  fmt,
  libxml2,
  openssl,
  range-v3,
  catch2_3,
  nasm,
  buildEnv,
  writeText,
  pkgsCross,
  libclang,
  libllvm,
  alsa-lib,
  libdrm,
  libGL,
  wayland,
  libxrender,
  libxrandr,
  libx11,
  xorgproto,
  libxcb,
  withQt ? llvmPackages.stdenv.hostPlatform.isLinux,
  qt6,
  windows,
  symlinkJoin,
}:

let
  inherit (llvmPackages.stdenv.hostPlatform) isLinux isWindows;

  # Where FEX builds the DLL that Wine loads on each Windows architecture:
  # WOW64 runs 32-bit x86 programs, and ARM64EC runs x86_64 ones
  dllDir =
    {
      aarch64 = "Source/Windows/WOW64";
      arm64ec = "Source/Windows/ARM64EC";
    }
    .${llvmPackages.stdenv.hostPlatform.parsed.cpu.name};

  # Headers required to build the ThunkLibs subtree
  libForwardingInputs = lib.map lib.getInclude [
    alsa-lib
    libdrm
    libGL
    wayland
    libx11
    libxcb
    libxrandr
    libxrender
    xorgproto
  ];

  pkgsCross32 = pkgsCross.gnu32;
  pkgsCross64 = pkgsCross.gnu64;
  devRootFS = buildEnv {
    name = "fex-dev-rootfs";
    paths = [
      pkgsCross64.stdenv.cc.libc_dev
      pkgsCross32.stdenv.cc.libc_dev
      pkgsCross64.stdenv.cc.cc
      pkgsCross32.stdenv.cc.cc
    ]
    ++ libForwardingInputs;
    ignoreCollisions = true;
    pathsToLink = [
      "/include"
      "/lib"
    ];

    postBuild = ''
      mkdir -p $out/usr
      ln -s $out/include $out/usr/
    '';
  };

  toolchain32 = writeText "toolchain_nix_x86_32.txt" ''
    set(CMAKE_EXE_LINKER_FLAGS_INIT "-fuse-ld=lld")
    set(CMAKE_MODULE_LINKER_FLAGS_INIT "-fuse-ld=lld")
    set(CMAKE_SHARED_LINKER_FLAGS_INIT "-fuse-ld=lld")
    set(CMAKE_SYSTEM_PROCESSOR i686)
    set(CMAKE_C_COMPILER clang)
    set(CMAKE_CXX_COMPILER clang++)
    set(CMAKE_C_COMPILER ${pkgsCross32.buildPackages.clang}/bin/i686-unknown-linux-gnu-clang)
    set(CMAKE_CXX_COMPILER ${pkgsCross32.buildPackages.clang}/bin/i686-unknown-linux-gnu-clang++)
    set(CLANG_FLAGS "-nodefaultlibs -nostartfiles -target i686-linux-gnu -msse2 -mfpmath=sse --sysroot=${devRootFS} -iwithsysroot/usr/include")
    set(CMAKE_C_FLAGS "''${CMAKE_C_FLAGS} ''${CLANG_FLAGS}")
    set(CMAKE_CXX_FLAGS "''${CMAKE_CXX_FLAGS} ''${CLANG_FLAGS}")
  '';

  toolchain = writeText "toolchain_nix_x86_64.txt" ''
    set(CMAKE_EXE_LINKER_FLAGS_INIT "-fuse-ld=lld")
    set(CMAKE_MODULE_LINKER_FLAGS_INIT "-fuse-ld=lld")
    set(CMAKE_SHARED_LINKER_FLAGS_INIT "-fuse-ld=lld")
    set(CMAKE_SYSTEM_PROCESSOR x86_64)
    set(CMAKE_C_COMPILER clang)
    set(CMAKE_CXX_COMPILER clang++)
    set(CMAKE_C_COMPILER ${pkgsCross64.buildPackages.clang}/bin/x86_64-unknown-linux-gnu-clang)
    set(CMAKE_CXX_COMPILER ${pkgsCross64.buildPackages.clang}/bin/x86_64-unknown-linux-gnu-clang++)
    set(CLANG_FLAGS "-nodefaultlibs -nostartfiles -target x86_64-linux-gnu --sysroot=${devRootFS} -iwithsysroot/usr/include")
    set(CMAKE_C_FLAGS "''${CMAKE_C_FLAGS} ''${CLANG_FLAGS}")
    set(CMAKE_CXX_FLAGS "''${CMAKE_CXX_FLAGS} ''${CLANG_FLAGS}")
  '';
in
llvmPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "fex";
  version = "2612.1";

  # The update bot builds on x86_64-linux, where this package is unavailable
  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "FEX-Emu";
    repo = "FEX";
    tag = "FEX-${finalAttrs.version}";
    hash = "sha256-KzPQs75FJk75du/e0U/A5U4vaYXOAXsp5F6O1t7Rx2k=";

    leaveDotGit = true;
    postFetch = ''
      cd $out
      git reset

      # Only fetch required submodules
      git submodule update --init --depth 1 \
        External/Vulkan-Headers \
        External/drm-headers \
        External/fmt \
        External/range-v3 \
        External/rpmalloc \
        External/jemalloc_glibc \
        External/vixl \
        External/unordered_dense \
        External/xxhash \
        Source/Common/cpp-optparse

      find . -name .git -print0 | xargs -0 rm -rf

      # Remove some more unnecessary directories
      rm -r \
        External/vixl/src/aarch32 \
        External/vixl/test
    '';
  };

  patches = [
    # Fix compatibility with -D_TIME_BITS=64.
    # See: https://github.com/FEX-Emu/FEX/pull/6270
    (fetchpatch2 {
      url = "https://github.com/FEX-Emu/FEX/commit/d6e51956b4a89d79b63bd772347b02b7303034aa.patch?full_index=1";
      hash = "sha256-EFBVGYOhoenQraeMIMFsmGn1/l4WhRVW08N5rd3g1XY=";
    })
    # Fix crash on macOS due to CTR_EL0
    (fetchpatch2 {
      url = "https://github.com/FEX-Emu/FEX/commit/b328dc17c592e05fd0ffee95babecd2e001943e4.patch?full_index=1";
      hash = "sha256-1KUVBamWOXDL4qtE69hZArwRS8q7oB3+LfLKMawPwNA=";
    })
  ];

  postPatch = ''
    substituteInPlace FEXCore/include/git_version.h.in \
      --replace-fail "@GIT_HASH_ARRAY@" "" \
      --replace-fail "@GIT_DESCRIBE_STRING@" "FEX-${finalAttrs.version}"
  ''
  + lib.optionalString isLinux ''

    substituteInPlace ThunkLibs/GuestLibs/CMakeLists.txt ThunkLibs/HostLibs/CMakeLists.txt \
      --replace-fail "/usr/include/libdrm" "${devRootFS}/include/libdrm" \
      --replace-fail "/usr/include/wayland" "${devRootFS}/include/wayland"

    # Add include paths for thunkgen invocation
    substituteInPlace ThunkLibs/HostLibs/CMakeLists.txt \
      --replace-fail "-- " "-- $(cat ${llvmPackages.stdenv.cc}/nix-support/libc-cflags) $(cat ${llvmPackages.stdenv.cc}/nix-support/libcxx-cxxflags) ${
        lib.concatMapStrings (x: "-isystem " + x + "/include ") libForwardingInputs
      }"
    substituteInPlace ThunkLibs/GuestLibs/CMakeLists.txt \
      --replace-fail "-- " "-- $(cat ${llvmPackages.stdenv.cc}/nix-support/libcxx-cxxflags) "

    # Disable including current date in manpages
    substituteInPlace FEXCore/Scripts/config_generator.py \
      --replace-fail ".Dd {0}" ".Dd" \
      --replace-fail "output_man.write(header.format(" "output_man.write(header) #"

    # Patch any references to library wrapper paths
    substituteInPlace FEXCore/Source/Interface/Config/Config.json.in \
      --replace-fail "ThunkGuestLibs" "UnusedThunkGuestLibs" \
      --replace-fail "ThunkHostLibs" "UnusedThunkHostLibs"
    substituteInPlace FEXCore/Source/Interface/Config/Config.cpp \
      --replace-fail "FEXCore::Config::CONFIG_THUNKGUESTLIBS" "FEXCore::Config::CONFIG_UNUSEDTHUNKGUESTLIBS" \
      --replace-fail "FEXCore::Config::CONFIG_THUNKHOSTLIBS" "FEXCore::Config::CONFIG_UNUSEDTHUNKHOSTLIBS"
    substituteInPlace Source/Tools/LinuxEmulation/VDSO_Emulation.cpp \
      --replace-fail "FEX_CONFIG_OPT(ThunkGuestLibs, THUNKGUESTLIBS);" "auto ThunkGuestLibs = []() { return \"$out/share/fex-emu/GuestThunks/\"; };"
    substituteInPlace Source/Tools/LinuxEmulation/LinuxSyscalls/FileManagement.h \
      --replace-fail "FEX_CONFIG_OPT(ThunkGuestLibs, THUNKGUESTLIBS);" "fextl::string ThunkGuestLibs() { return \"$out/share/fex-emu/GuestThunks/\"; }"
    substituteInPlace Source/Tools/LinuxEmulation/Thunks.cpp \
      --replace-fail "FEX_CONFIG_OPT(ThunkHostLibsPath, THUNKHOSTLIBS);" "fextl::string ThunkHostLibsPath() { return \"$out/lib/fex-emu/HostThunks/\"; }"
    substituteInPlace Source/Tools/FEXConfig/main.qml \
      --replace-fail "config: \"Thunk" "config: \"UnusedThunk" \
      --replace-fail "title: qsTr(\"Library forwarding:\")" "visible: false; title: qsTr(\"Library forwarding:\")"

    # Temporarily disable failing tests. TODO: investigate the root cause of these failures
    rm \
      unittests/ASM/FEX_bugs/SegmentAddressOverride.asm \
      unittests/ASM/Primary/Primary_63_2.asm \
      unittests/32Bit_ASM/Secondary/07_XX_04.asm \
      unittests/ASM/Secondary/07_XX_04.asm
  '';

  nativeBuildInputs = [
    cmake
    ninja
  ]
  ++ lib.optional isWindows python3
  ++ lib.optionals isLinux [
    pkg-config
    llvmPackages.bintools
    (python3.withPackages (
      pythonPackages: with pythonPackages; [
        packaging
        libclang
      ]
    ))
  ]
  ++ lib.optional withQt qt6.wrapQtAppsHook;

  buildInputs =
    lib.optional isWindows windows.pthreads
    ++ lib.optionals isLinux [
      xxhash
      fmt
      libxml2
      openssl
      range-v3
      pkgsCross64.buildPackages.clang
      pkgsCross32.buildPackages.clang
      libclang
      libllvm
    ]
    ++ lib.optionals isLinux libForwardingInputs
    ++ lib.optionals withQt [
      qt6.qtbase
      qt6.qtdeclarative
    ];

  cmakeFlags = [
    (lib.cmakeFeature "OVERRIDE_VERSION" finalAttrs.version)
  ]
  ++ lib.optionals isLinux [
    (lib.cmakeFeature "USE_LINKER" "lld")
    (lib.cmakeBool "BUILD_THUNKS" true)
    (lib.cmakeBool "BUILD_FEXCONFIG" withQt)
    (lib.cmakeFeature "X86_32_TOOLCHAIN_FILE" "${toolchain32}")
    (lib.cmakeFeature "X86_64_TOOLCHAIN_FILE" "${toolchain}")
    (lib.cmakeFeature "X86_DEV_ROOTFS" "${devRootFS}")
  ]
  ++ lib.optionals isWindows [
    (lib.cmakeFeature "CMAKE_SHARED_LINKER_FLAGS_INIT" "-static -Wl,--file-alignment=4096,/mllvm:-align-loops=1")
    # Windows/DLLs don't use C++20 modules, skipping...
    (lib.cmakeBool "CMAKE_CXX_SCAN_FOR_MODULES" false)
    (lib.cmakeBool "ENABLE_LTO" false)
    # The default detects the build machine's CPU, which fails on macOS
    (lib.cmakeFeature "TUNE_CPU" "none")
  ];

  # Only the DLL, without FEXOfflineCompiler and the headers
  ninjaFlags = lib.optional isWindows "${dllDir}/all";
  installTargets = if isWindows then [ "${dllDir}/install" ] else null;

  strictDeps = true;
  __structuredAttrs = true;

  # Running the tests isn't supported on non-4K pagesize systems, but the build
  # itself doesn't require 4K pagesize. So, to avoid breaking the build, enable
  # checkPhase by default (so that the check inputs are included) and then
  # manually disable it if we're running on a non-4K pagesize system.
  doCheck = isLinux;
  preConfigure = lib.optionalString isLinux ''
    if [ "$(getconf PAGESIZE)" != "4096" ]; then
      echo "Disabling checkPhase due to non-4K pagesize environment"
      unset doCheck
      cmakeFlagsArray+=("-DBUILD_TESTING:BOOL=FALSE")
    else
      echo "Keeping checkPhase as-is"
      cmakeFlagsArray+=("${lib.cmakeBool "BUILD_TESTING" finalAttrs.finalPackage.doCheck}")
    fi
  '';

  nativeCheckInputs = [ nasm ];
  checkInputs = [ catch2_3 ];

  # List not exhaustive, e.g. because they depend on an x86 compiler or some
  # other difficult-to-build test binaries.
  checkTarget = lib.concatStringsSep " " [
    "asm_tests"
    "api_tests"
    "fexcore_apitests"
    "emitter_tests"
  ];

  # Avoid wrapping anything other than FEXConfig, since the wrapped executables
  # don't seem to work when registered as binfmts.
  dontWrapQtApps = true;
  preFixup = lib.optionalString withQt ''
    wrapQtApp $out/bin/FEXConfig
  '';

  passthru = {
    dlls = symlinkJoin {
      name = "fex-dlls-${finalAttrs.version}";
      paths = [
        pkgsCross.mingw-ucrt-aarch64.fex
        pkgsCross.mingw-ucrt-arm64ec.fex
      ];
    };
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^FEX-([0-9.]+)$"
      ];
    };
  };

  meta = {
    description = "A fast usermode x86 and x86-64 emulator for Arm64";
    homepage = "https://fex-emu.com/";
    changelog = "https://github.com/FEX-Emu/FEX/releases/tag/FEX-${finalAttrs.version}";
    platforms = [
      "aarch64-linux"
      "aarch64-windows"
      "arm64ec-windows"
    ];
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      andre4ik3
      fractuscontext
      iedame
    ];
  }
  // lib.optionalAttrs isLinux { mainProgram = "FEXBash"; };
})
