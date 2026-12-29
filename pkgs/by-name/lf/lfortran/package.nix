{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ctestCheckHook,
  python3,
  llvmPackages,
  pkg-config,
  re2c,
  bison,
  zlib,
  zstd,
  pandoc,
  ninja,
  makeBinaryWrapper,
  callPackage,
  nix-update-script,
  testers,
  libunwind,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lfortran";
  version = "0.71.0";

  src = fetchFromGitHub {
    owner = "lfortran";
    repo = "lfortran";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/2PN9P7AEzJa9Wn3FbswXwirFX5cTKF7jO6ufOZgeqI=";
  };

  strictDeps = true;

  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
    re2c
    bison
    pandoc
    ninja
    makeBinaryWrapper
  ];

  nativeCheckInputs = [
    ctestCheckHook
    python3.pkgs.tomli
  ];

  dontUseNinjaCheck = true;

  disabledTests =
    lib.optionals stdenv.hostPlatform.isDarwin [
      # Sandboxed builds lack access to Metal GPU devices
      "test_gpu_launch_geometry_metal"
      "test_gpu_metal_runtime"
      "test_gpu_metal_memory"
      # Sandboxed builds lack pseudo-terminal (PTY) access
      "test_repl"
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      # The built-in LLD looks for GCC's startup objects in a single
      # Conda/FHS-style prefix. Nix splits GCC, glibc and their crt*.o files
      # across separate store paths, so the built-in linker cannot discover a
      # toolchain here. The binary defaults to the external clang driver.
      "test_lld_toolchain_discovery"
    ];

  buildInputs = [
    llvmPackages.lld
    llvmPackages.llvm
    zstd
    zlib
    # For the shebangs of the DWARF scripts that `lfortran -g` runs.
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libunwind
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" true)
    (lib.cmakeBool "LFORTRAN_BUILD_ALL" true)
    (lib.cmakeFeature "CMAKE_POLICY_DEFAULT_CMP0074" "NEW")
    (lib.cmakeBool "WITH_ZLIB" true)
    (lib.cmakeBool "USE_DYNAMIC_ZLIB" true)
    (lib.cmakeBool "WITH_ZSTD" true)
    (lib.cmakeBool "USE_DYNAMIC_ZSTD" true)
    (lib.cmakeBool "WITH_LLVM" true)
    (lib.cmakeBool "WITH_LSP" true)
    (lib.cmakeBool "WITH_STACKTRACE" false)
    (lib.cmakeBool "WITH_RUNTIME_STACKTRACE" true)
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "share/lfortran/lib")
    # Since v0.68.0 CMake runs build0.sh via a POSIX shell found as an
    # executable named `shell` (LFortran's cross-platform Pixi env). Instead of
    # packaging that, reuse the build platform's bash via the same variable.
    (lib.cmakeFeature "LFORTRAN_SHELL" stdenv.shell)
  ];

  postPatch = ''
    patchShebangs build0.sh
    substituteInPlace build0.sh \
      --replace-fail "source ci/version.sh" "echo \"${finalAttrs.version}\" > version"

    # LFortran links LLD and LLVM statically, globbing libLLVM*.a. Our LLVM is
    # built with Polly, so libLLVMLTO.a references getPollyPluginInfo(), which
    # only libPolly.a provides (llvm-config --link-static --libs lto lists
    # -lPolly -lPollyISL). Include the Polly archives in that glob.
    substituteInPlace src/bin/CMakeLists.txt \
      --replace-fail \
        'file(GLOB _llvm_static_libs "''${LLVM_LIBRARY_DIR}/libLLVM*.a")' \
        'file(GLOB _llvm_static_libs "''${LLVM_LIBRARY_DIR}/libLLVM*.a" "''${LLVM_LIBRARY_DIR}/libPolly*.a")'
  '';

  preCheck = ''
    export LFORTRAN_LINKER=cc
  '';

  doCheck = true;

  # clang links executables; `-g` runs llvm-dwarfdump (and dsymutil on Darwin).
  # Default to the external driver: LFortran's built-in LLD cannot discover a
  # Nix toolchain (see disabledTests above). Users can still pass
  # `--linker=lld` explicitly.
  postInstall = ''
    wrapProgram $out/bin/lfortran \
      --set-default LFORTRAN_LINKER clang \
      --prefix PATH : ${
        lib.makeBinPath [
          llvmPackages.clang
          llvmPackages.llvm
        ]
      }
  '';

  setupHook = ./setup-hook.sh;

  passthru = {
    updateScript = nix-update-script { };

    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
      };

      compile-and-run = callPackage ./tests/compile-and-run.nix {
        lfortran = finalAttrs.finalPackage;
      };

      debug-info = callPackage ./tests/debug-info.nix {
        lfortran = finalAttrs.finalPackage;
      };

      fpm = callPackage ./tests/fpm.nix {
        lfortran = finalAttrs.finalPackage;
      };

      integration = callPackage ./tests/integration.nix {
        lfortran = finalAttrs.finalPackage;
      };

      toml-f = callPackage ./tests/toml-f.nix {
        lfortran = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    description = "Modern interactive LLVM-based Fortran compiler";
    homepage = "https://lfortran.org/";
    changelog = "https://github.com/lfortran/lfortran/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ taranarmo ];
    mainProgram = "lfortran";
    platforms = lib.platforms.unix;
  };
})
