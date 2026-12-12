{
  lib,
  stdenv,
  fetchFromGitHub,
  symlinkJoin,
  pkgsCross,
  windows,
  cmake,
  ninja,
  python3,
  nix-update-script,
}:

let
  version = "2612";

  dlls = {
    aarch64 = "wow64fex";
    arm64ec = "arm64ecfex";
  };

  meta = {
    description = "FEX x86 emulator DLLs for ARM64 Wine (libarm64ecfex.dll and libwow64fex.dll)";
    homepage = "https://fex-emu.com/";
    changelog = "https://github.com/FEX-Emu/FEX/releases/tag/FEX-${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    maintainers = with lib.maintainers; [ fractuscontext ];
  };
in
if !stdenv.hostPlatform.isWindows then
  symlinkJoin {
    pname = "fex-dlls";
    inherit version;

    paths = [
      pkgsCross.mingw-ucrt-aarch64.fex-dlls
      pkgsCross.mingw-ucrt-arm64ec.fex-dlls
    ];

    strictDeps = true;
    __structuredAttrs = true;

    passthru.updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^FEX-(\\d+(?:\\.\\d+)?)$"
      ];
    };

    meta = meta // {
      platforms = [
        "aarch64-darwin"
        "aarch64-linux"
      ];
    };
  }
else
  stdenv.mkDerivation (finalAttrs: {
    pname = "fex-dlls";
    inherit version;

    src = fetchFromGitHub {
      owner = "FEX-Emu";
      repo = "FEX";
      tag = "FEX-${finalAttrs.version}";
      hash = "sha256-Qd4CPEhiAU6OQkAxVpc0/tcEn+C+9/RjCiXufiFWKtI=";

      # Only the submodules this build uses, as in nixpkgs' fex package; the test
      # binary repositories alone are hundreds of MB
      leaveDotGit = true;
      postFetch = ''
        cd $out
        git reset
        git submodule update --init --depth 1 \
          External/Vulkan-Headers \
          External/drm-headers \
          External/fmt \
          External/range-v3 \
          External/rpmalloc \
          External/unordered_dense \
          External/vixl \
          External/xxhash \
          Source/Common/cpp-optparse
        find . -name .git -print0 | xargs -0 rm -rf
        rm -r External/vixl/src/aarch32 External/vixl/test
      '';
    };

    postPatch = ''
      substituteInPlace FEXCore/include/git_version.h.in \
        --replace-fail "@GIT_HASH_ARRAY@" "" \
        --replace-fail "@GIT_DESCRIBE_STRING@" "FEX-${finalAttrs.version}"

      # The DLLs link -nostdlib against FEX's own CRT (Source/Windows/Common/CRT), not
      # the UCRT, which carries the functions libc++ needs (e.g. _strtod_l). The
      # locale.cpp in nixpkgs' libc++.a for MinGW also imports these two, so add them
      # there; FEX only has the "C" locale. The UCRT itself is not touched
      cat >> Source/Windows/Common/CRT/String.cpp <<'EOF'

      DLLEXPORT_FUNC(int, _isdigit_l, (int C, _locale_t)) {
        return C >= '0' && C <= '9';
      }

      DLLEXPORT_FUNC(int, _isxdigit_l, (int C, _locale_t)) {
        return (C >= '0' && C <= '9') || (C >= 'a' && C <= 'f') || (C >= 'A' && C <= 'F');
      }
      EOF
    '';

    nativeBuildInputs = [
      cmake
      ninja
      python3
    ];

    buildInputs = [ windows.pthreads ];

    strictDeps = true;
    __structuredAttrs = true;

    cmakeFlags = [
      (lib.cmakeFeature "CMAKE_DLLTOOL" "${stdenv.cc.targetPrefix}dlltool")
      (lib.cmakeFeature "CMAKE_SHARED_LINKER_FLAGS_INIT" "-static -Wl,--file-alignment=4096,/mllvm:-align-loops=1")
      (lib.cmakeFeature "CMAKE_C_STANDARD_LIBRARIES" "")
      (lib.cmakeFeature "CMAKE_CXX_STANDARD_LIBRARIES" "")
      # CMake's C++20 module scan runs clang-scan-deps without cc-wrapper's include
      # paths, and FEX uses no modules
      (lib.cmakeBool "CMAKE_CXX_SCAN_FOR_MODULES" false)
      (lib.cmakeBool "FMT_MODULE" false)
      # Flags from FEX's .github/workflows/wine_build
      (lib.cmakeFeature "OVERRIDE_VERSION" "FEX-${finalAttrs.version}")
      (lib.cmakeBool "BUILD_TESTING" false)
      (lib.cmakeBool "ENABLE_LTO" false)
      (lib.cmakeBool "ENABLE_ASSERTIONS" false)
      (lib.cmakeBool "ENABLE_JEMALLOC_GLIBC_ALLOC" false)
      (lib.cmakeFeature "TUNE_ARCH" "generic")
      (lib.cmakeFeature "TUNE_CPU" "none")
      (lib.cmakeBool "RANGES_NATIVE" false)
    ];

    ninjaFlags = [ dlls.${stdenv.hostPlatform.parsed.cpu.name} ];

    installPhase = ''
      runHook preInstall
      install -Dm644 -t $out/lib/wine/aarch64-windows Bin/lib${
        dlls.${stdenv.hostPlatform.parsed.cpu.name}
      }.dll
      runHook postInstall
    '';

    meta = meta // {
      platforms = [
        "aarch64-windows"
        "arm64ec-windows"
      ];
    };
  })
