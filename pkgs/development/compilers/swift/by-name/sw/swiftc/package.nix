{
  lib,
  apple-sdk_14,
  apple-sdk_26,
  apple-sdk_27,
  bootstrapStage,
  buildSwiftPackages,
  cmake,
  darwin,
  fetchFromGitHub,
  libedit,
  libffi,
  libuuid,
  libxml2,
  llvmPackages,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  llvmPackages_upstream,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  llvmPackages_upstream,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  llvm_libtool,
  ninja_1_11,
  patchesForVersion,
  perl,
  python3,
  srcOnly,
  stdenv,
  stdenvNoCC,
  stdlib,
  swift-cmark,
  swift-corelibs-libdispatch,
  swift-syntax,
  xcbuild,
  xz,
  zlib,
  zstd,
  swift_release,
  swift_sources,
  # This matches _SWIFT_DEFAULT_COMPONENTS, with specific components disabled.
  swiftComponents ? [
    "autolink-driver"
    #    "clang-builtin-headers"
    #    "clang-resource-dir-symlink"
    "compiler"
    "compiler-swift-syntax-lib"
    #    "dev"
    #    "llvm-toolchain-dev-tools"
    "license"
    "sdk-overlay"
    #    "stdlib-experimental"
    "swift-syntax-lib"
    #    "testsuite-tools"
    "toolchain-dev-tools"
    "toolchain-tools"
    #    "tools"
  ]
  # Only build editor integration in the final compiler. It’s not needed for the bootstrap compiler or stdlib.
  ++ lib.optionals (lib.versions.majorMinor swift_release != "6.2" && bootstrapStage == 2) (
    [
      "editor-integration"
      "sourcekit-inproc"
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      "sourcekit-xpc-service"
    ]
  )
  ++ lib.optionals (stdlib == null) [
    "back-deployment"
    "sdk-overlay"
    "static-mirror-lib"
    "stdlib"
    "swift-remote-mirror"
    "swift-remote-mirror-headers"
  ],
}:

let
  # Swift 6.2.4 requires different settings and disables LTO to improve build times.
  isBootstrapToolchain62 = lib.versions.majorMinor swift_release == "6.2";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  enableLTO =
    let
      swiftLlvmMajor = lib.versions.major llvmPackages.release_version;
      upstreamLlvmMajor = lib.versions.major llvmPackages_upstream.release_version;
    in
    # LTO requires using LLD from the Swift LLVM fork, but the fork’s LLVM version needs to be at least as new as the
    # default LLVM version in Nixpkgs. Otherwise, Clang may generate bitcode it does not understand.
    lib.versionAtLeast swiftLlvmMajor upstreamLlvmMajor
    # Disable LTO when building the bootstrap toolchain.
    && !isBootstrapToolchain62;

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # SDK versions past 14.x don’t work with the c++-based bootstrap compiler due to unconditionally exposing macros.
  build-sdk =
    if bootstrapStage == 2 then
      (if isBootstrapToolchain62 then apple-sdk_26 else apple-sdk_27)
    else
      apple-sdk_14;

  # `buildSwiftPackages` is always the previous stage. Building the stage 2 compiler requires linking against the
  # separately built stdlib because it does not build its own. Override the stage 1 compiler to use it.
  # Otherwise, packages with macros will fail to build with missing symbols in Swift Syntax.
  swift =
    if bootstrapStage == 2 then
      buildSwiftPackages.swift.override { inherit stdlib; }
    else
      buildSwiftPackages.swift;

  # Only use early Swift compiler driver if the version of the bootstrap compiler matches the target compiler.
  swift-driver = lib.optionalDrvAttr (
    swift != null && lib.getVersion swift == swift_release
  ) swift.swift-driver or null;

  inherit (llvmPackages)
    clang
    clang-unwrapped
    llvm

    libclang
    libllvm
    ;

  lld =
    if stdenv.hostPlatform.isDarwin then
      # Darwin can use LLD unwrapped because install names ensure it can find the linked dylibs.
      # The wrapped version also doesn’t seem to work on Darwin.
      llvmPackages.lld
    else
      stdenvNoCC.mkDerivation {
        # The linker in `llvmPackages.lld` isn’t wrapped, which causes the build to fail due to missing rpaths.
        pname = "lld-wrapper";
        version = lib.getVersion llvmPackages.lld;

        buildCommand = ''
          mkdir -p "$out/bin"
          ln -s ${lib.getExe' llvmPackages.bintools "ld"} "$out/bin/ld"
          ln -s ${lib.getExe' llvmPackages.bintools "ld.lld"} "$out/bin/ld.lld"
        '';
      };

  inherit (darwin) sigtool;

  # https://github.com/NixOS/nixpkgs/issues/327836
  # Fail to build with ninja 1.13 when NIX_BUILD_CORES is low (Hydra or Github Actions).
  # Can reproduce using `nix --option cores 2 build -f . swift`.
  # Until we find out the exact cause, pin ninja to version 1.11.1.
  # Note: While upstream is pinned to a newer version of Ninja now, it still has this problem.
  ninja = ninja_1_11;

  doCheck = false; # TODO: Implement tests per https://github.com/swiftlang/swift/blob/main/docs/Testing.md.

  dylibExt = stdenv.hostPlatform.extensions.sharedLibrary;

  isNotSwiftSyntax = if bootstrapStage == 0 then c: !lib.hasInfix "swift-syntax" c else _: true;

  swiftComponents' = lib.filter isNotSwiftSyntax swiftComponents;

  withStaticLibsForLLDB = bootstrapStage == 2 && lib.versions.majorMinor swift_release != "6.2";

  swiftPlatform = stdenv.hostPlatform.swift.platform;

  srcs = {
    swift-experimental-string-processing = fetchFromGitHub {
      owner = "swiftlang";
      repo = "swift-experimental-string-processing";
      tag = "swift-${swift_release}-RELEASE";
      inherit (swift_sources.swift-experimental-string-processing) hash;
    };

    swift-syntax = srcOnly {
      inherit (swift-syntax)
        name
        version
        src
        patches
        stdenv
        ;
    };
  };
in

stdenv.mkDerivation (finalAttrs: {
  pname =
    "swiftc"
    + lib.optionalString (bootstrapStage == 0) "-cxx_bootstrap"
    + lib.optionalString (bootstrapStage == 1) "-bootstrap";
  version = swift_release;

  outputs = [
    "out"
    "dev"
    "doc"
    "man"
  ]
  ++ lib.optionals withStaticLibsForLLDB [
    # Static libs from the compiler build (needed to build LLDB).
    "static"
  ];

  src = fetchFromGitHub {
    owner = "swiftlang";
    repo = "swift";
    tag = "swift-${swift_release}-RELEASE";
    inherit (swift_sources.swift) hash;
  };

  postUnpack = lib.optionalString (bootstrapStage >= 1) ''
    ln -s ${lib.escapeShellArg srcs.swift-experimental-string-processing} "$NIX_BUILD_TOP/swift-experimental-string-processing"
    ln -s ${lib.escapeShellArg srcs.swift-syntax} "$NIX_BUILD_TOP/swift-syntax"
  '';

  patches = patchesForVersion {
    inherit (finalAttrs) version;
    inherit bootstrapStage libllvm;
    path = ./patches;
  };

  postPatch = ''
    # Swift doesn’t really _need_ LLVM’s build folder. It only needs to find a built LLVM, which we can provide.
    substituteInPlace cmake/modules/SwiftSharedCMakeConfig.cmake \
      --replace-fail "precondition_translate_flag(LLVM_BUILD_LIBRARY_DIR LLVM_LIBRARY_DIR)" ""

    # Fix the path to LLVM’s CMake modules.
    substituteInPlace lib/Basic/CMakeLists.txt \
      --replace-fail \''${LLVM_MAIN_SRC_DIR}/cmake/modules ${lib.escapeShellArg (lib.getDev libllvm)}/lib/cmake/llvm

    # Find `features.json` in Clang’s $out not LLVM’s.
    substituteInPlace lib/Option/CMakeLists.txt \
      --replace-fail \''${LLVM_BINARY_DIR} ${lib.escapeShellArg (lib.getBin clang-unwrapped)}

    # Make sure Swift can find Clang’s resource dir during the build.
    substituteInPlace stdlib/public/SwiftShims/swift/shims/CMakeLists.txt \
      --replace-fail \
        'set(clang_headers_location "''${LLVM_LIBRARY_OUTPUT_INTDIR}/clang/''${CLANG_VERSION${lib.optionalString (lib.versionAtLeast finalAttrs.version "6.0") "_MAJOR"}}")' \
        'set(clang_headers_location "${lib.getBin clang}/resource-root")'

    # Use absolute path references for `dlopen`.
    substituteInPlace stdlib/public/RuntimeModule/Compression.swift \
      --replace-fail liblzma${dylibExt} ${lib.escapeShellArg (lib.getLib xz)}/lib/liblzma${dylibExt} \
      --replace-fail libz${dylibExt} ${lib.escapeShellArg (lib.getLib zlib)}/lib/libz${dylibExt} \
      --replace-fail libzstd${dylibExt} ${lib.escapeShellArg (lib.getLib zstd)}/lib/libzstd${dylibExt}

    # Make sure Swift uses the external macro plugin server built with the compiler.
    substituteInPlace lib/Driver/DarwinToolChains.cpp \
      --replace-fail 'basePath, "usr", "bin", "swift-plugin-server"' "\"$out/bin/swift-plugin-server\""

    # Only build the runtime for aarch64-darwin. Universal builds aren’t really supported in nixpkgs,
    # and the dylibs in the SDK aren’t built as universal. Use `grep` to assert the change was made.
    sed -i cmake/modules/SwiftConfigureSDK.cmake \
      -e 's/^\( *\)remove_sdk_unsupported_archs(.*$/\1set(SWIFT_SDK_''${prefix}_ARCHITECTURES "arm64")/'
    grep -q 'set(SWIFT_SDK_''${prefix}_ARCHITECTURES "arm64")' cmake/modules/SwiftConfigureSDK.cmake
  '';

  dontFixCmake = true;

  cmakeFlags = [
    # The bootstrap is managed via Nix instead of upstream’s bootstrap-specific bootstrapping modes.
    (lib.cmakeFeature "BOOTSTRAPPING_MODE" "HOSTTOOLS")
    (lib.cmakeOptionType "list" "SWIFT_INSTALL_COMPONENTS" (lib.concatStringsSep ";" swiftComponents'))
    # Needs to be disabled in stage 0 to enable the C++ bootstrap.
    (lib.cmakeBool "SWIFT_ENABLE_SWIFT_IN_SWIFT" (bootstrapStage > 0))
    # Swift installs its dylibs to `$lib/lib/swift/host` instead of `$lib/lib`.
    (lib.cmakeFeature "CMAKE_INSTALL_NAME_DIR" "${placeholder "out"}/lib/swift/host")
    # Make Swift use Clang from nixpkgs instead of building its own.
    (lib.cmakeBool "SWIFT_PREBUILT_CLANG" true)
    (lib.cmakeFeature "SWIFT_NATIVE_CLANG_TOOLS_PATH" "${lib.getBin clang}/bin")
    (lib.cmakeFeature "SWIFT_NATIVE_LLVM_TOOLS_PATH" "${lib.getBin llvm}/bin")
    # Swift expects to find these relative to `$src`, but it only actually needs their final build products.
    # Instead of being built in the Swift derivation, they’re built separately. This tells CMake how to find them.
    (lib.cmakeFeature "Clang_DIR" "${lib.getDev libclang}/lib/cmake/clang")
    (lib.cmakeFeature "LLVM_DIR" "${lib.getDev libllvm}/lib/cmake/llvm")
    (lib.cmakeFeature "cmark-gfm_DIR" "${swift-cmark.out}/lib/cmake")
    # Swift defaults to 10.13, which is too old. Set the deployment target to the minimum supported in nixpkgs.
    (lib.cmakeFeature "SWIFT_DARWIN_DEPLOYMENT_VERSION_OSX" stdenv.hostPlatform.darwinMinVersion)
    (lib.cmakeFeature "SWIFT_HOST_TRIPLE" stdenv.hostPlatform.swift.triple)
    # Tests should only be built when building a regular compiler. The bootstrap compiler is not functional enough.
    (lib.cmakeBool "SWIFT_INCLUDE_TESTS" doCheck)
    # Swift Concurrency is needed to build the stage 1 compiler on Linux.
    (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_CONCURRENCY" true)
    # Linking with LLD is more compatible. The resulting shared libraries can be linked by either LLD or GNU ld.
    # The same is not true when linking with GNU ld. It’s also faster.
    (lib.cmakeFeature "CMAKE_LINKER_TYPE" "LLD")
  ]
  ++ lib.optionals (bootstrapStage == 1) [
    # Work around crashes in ownership verifier in the bootstrap compiler.
    # See https://github.com/swiftlang/swift/issues/84552#issuecomment-3409245634
    "-DCMAKE_Swift_FLAGS=-Xfrontend -disable-sil-ownership-verifier"
  ]
  ++ lib.optionals (bootstrapStage >= 1) [
    # These features are needed for the final build due to using unguarded macros in the SDK required to build it.
    (lib.cmakeBool "SWIFT_BUILD_SWIFT_SYNTAX" true)
    (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_OBSERVATION" true)
    (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_STRING_PROCESSING" true)
    # Synchronization is required to build Foundation.
    (lib.cmakeBool "SWIFT_ENABLE_SYNCHRONIZATION" true)
    # The stage 1 compiler needs to support backtracing to link against a stdlib with backtracing support.
    #
    # When building the stdlib, Swift first builds itself using the stdlib from the bootstrap compiler, then it builds
    # the stdlib using that compiler. This is necessary because Swift does not support building the stdlib with a
    # different compiler version than the stdlib version.
    #
    # This isn’t necessary when building the stage 1 compiler for Swift 6.2.4 because it uses the stage 0 C++ bootstrap
    # compiler, but newer versions of Swift use a fully-featured Swift 6.2.4 to build their stage 1 compilers.
    (lib.cmakeBool "SWIFT_ENABLE_BACKTRACING" true)
  ]
  ++ lib.optionals (bootstrapStage >= 2) (
    [
      # Enable the remaining features.
      (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_CXX_INTEROP" true)
      (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_DIFFERENTIABLE_PROGRAMMING" true)
      (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_DISTRIBUTED" true)
      (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_PARSER_VALIDATION" true)
      (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_POINTER_BOUNDS" true)
      (lib.cmakeBool "SWIFT_ENABLE_EXPERIMENTAL_RUNTIME_MODULE" true)
      (lib.cmakeBool "SWIFT_ENABLE_VOLATILE" true)
      (lib.cmakeBool "SWIFT_ENABLE_RUNTIME_MODULE" true)
      (lib.cmakeBool "SWIFT_STDLIB_ENABLE_STRICT_AVAILABILITY" true)
    ]
<<<<<<< HEAD
<<<<<<< HEAD
    ++ lib.optionals (!isBootstrapToolchain62) (
=======
<<<<<<< HEAD
    ++ lib.optionals (!isBootstrapToolchain62) (
=======
    ++ lib.optionals enableLTO (
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    ++ lib.optionals enableLTO (
=======
    ++ lib.optionals (!isBootstrapToolchain62) (
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      [
        # Build Swift with LTO for better performance. Only enable it for tools. The stdlib will enable it separately.
        (lib.cmakeFeature "SWIFT_TOOLS_ENABLE_LTO" "thin")
      ]
      ++ lib.optionals stdenv.cc.bintools.isGNU [
        # Use `llvm-ar` and `llvm-ranlib` when LTO is enabled, or builds will fail due missing symbol tables in archives.
        # e.g., `error: lib/libswiftDemangling.a: no archive symbol table (run ranlib)`.
        (lib.cmakeFeature "CMAKE_AR" (lib.getExe' llvm "llvm-ar"))
        (lib.cmakeFeature "CMAKE_RANLIB" (lib.getExe' llvm "llvm-ranlib"))
        # Make sure Swift is built with a consistent toolchain version. This doesn’t matter for non-LTO builds, but it causes
        # LTO builds to fail when objects built with a newer Clang are processed by the Swift Clang’s libLTO.
        (lib.cmakeFeature "CMAKE_C_COMPILER" (lib.getExe' clang "clang"))
        (lib.cmakeFeature "CMAKE_CXX_COMPILER" (lib.getExe' clang "clang++"))
      ]
    )
  );

  env = {
    # Swift uses `<arch>-apple.macosx` triples instead of `<arch>-apple-darwin`, which causes tons of warnings.
    NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING = true;
    NIX_CFLAGS_COMPILE = toString (
      # Swift compiles some of its stdlib for older deployment targets without using availability checks.
      [ "-Wno-error=unguarded-availability" ]
      # Enable fat LTO (ELF only). This allows the compiler and stdlib to built with LTO while not requiring
      # dependent packages to require a linker plugin to read the LLVM bitcode.
      ++ lib.optionals (bootstrapStage == 2 && stdenv.hostPlatform.isElf) [ "-ffat-lto-objects" ]
    );
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    # Avoid the following error when running `install_name_tool`:
    #    changing install names or rpaths can't be redone for: <some exe> (for architecture arm64) because larger updated load commands do not fit
    NIX_LDFLAGS = "-headerpad_max_install_names";
  };

  preConfigure =
    # Swift 6.2 needs to weakly link against `swift_coroFrameAlloc`, which is only in the 26.0 SDK.
    # Unfortunately, the 26.0 SDK uses unguarded macros, so the C++ bootstrap compiler has to use the 14.4 SDK.
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      if [ $NIX_APPLE_SDK_VERSION -lt 260000 ]; then
        NIX_LDFLAGS+=" -undefined dynamic_lookup"
      fi
    ''
    + lib.optionalString (swift-driver != null) ''
      appendToVar cmakeFlags "-DSWIFT_EARLY_SWIFT_DRIVER_BUILD:PATH=${lib.escapeShellArg (lib.getBin swift-driver)}/bin"
    ''
    + lib.optionalString (bootstrapStage >= 1) ''
      appendToVar cmakeFlags "-DSWIFT_PATH_TO_STRING_PROCESSING_SOURCE:PATH=$NIX_BUILD_TOP/swift-experimental-string-processing"
      appendToVar cmakeFlags "-DSWIFT_PATH_TO_SWIFT_SYNTAX_SOURCE:PATH=$NIX_BUILD_TOP/swift-syntax"
    '';

  postConfigure =
    # Make sure `swift` can locate the C and C++ standard library relative to `swift` binary in `bin`.
    ''
      ln -s ${lib.escapeShellArg (lib.getExe' clang "clang")} bin/clang
    '';

  strictDeps = true;

  ninjaFlags = swiftComponents';

  nativeBuildInputs = [
    cmake
    lld
    ninja
    perl # For pod2man
    python3
    swift
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    llvm_libtool
    sigtool
    xcbuild
  ];

  buildInputs = [
    libedit
    libffi
    libllvm
    libxml2
    swift-cmark.out
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ build-sdk ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    libuuid
    (swift-corelibs-libdispatch.override { useSwift = false; })
  ];

  inherit doCheck;

  postInstall =
    # Swift 6 installs private Swift Syntax dylibs to $lib/lib/swift/host/compiler, which `CMAKE_INSTALL_NAME_DIR`
    # mangles to the wrong paths.
    # Fix up the install names of all the dylibs generated by the build process. fixupDarwinDylibNames doesn’t work.
    ''
      while IFS= read -d "" dylib; do
        dylib_name=$(basename "$dylib")
        echo "$dylib: fixing dylib"
        install_name_tool "$dylib" -id "$dylib"
      done < <(find "''${!outputLib}/lib/swift/host/compiler" -name '*.dylib' -print0)
      readarray -t -d "" args < <(
        find "''${!outputLib}/lib/swift/host/compiler" -name '*.dylib' \
          -printf "-change\0''${!outputLib}/lib/swift/host/%f\0%p\0"
      )
      while IFS= read -d "" exe; do
        if [[ "$exe" != *.a ]] && LC_ALL=C isMachO "$exe"; then
          res=$(install_name_tool "$exe" "''${args[@]}" 2>&1)
          if [[ "$res" =~ invalidate ]]; then codesign -s - -f "$exe"; fi
        fi
      done < <(find "$out" -type f -print0)
    ''
    # Swift installs some back-deployment and stdlib components as part of the compiler component. Delete them.
    + lib.optionalString (stdlib != null) ''
      rm -rf "''${!outputLib}/lib/swift/${swiftPlatform}"
      rm -rf "''${!outputLib}/lib/swift-6.2"
      rm -rf "''${!outputLib}/lib/swift_static"
    ''
    # Remove early Swift Driver from `$out/bin`. It will be supplied by the `swift` derivation.
    + lib.optionalString (swift-driver != null) ''
      declare -a swiftDriverFiles=(
        swift
        swift-driver
        swift-help
        swift-legacy-driver
        swiftc
        swiftc-legacy-driver
      )
      for file in "''${swiftDriverFiles[@]}"; do
        rm "''${!outputBin}/bin/$file"
      done
      ln -s swift-frontend "''${!outputBin}/bin/swift"
      ln -s swift-frontend "''${!outputBin}/bin/swiftc"
    ''
    + lib.optionalString withStaticLibsForLLDB (
      ''
        mkdir -p "$static/lib"

        # Copy Swift compiler libraries needed by LLDB into $static. The following list should match the ones found at:
        # - https://github.com/swiftlang/llvm-project/blob/swift-$swiftVersion-RELEASE/lldb/source/Plugins/ExpressionParser/Swift/CMakeLists.txt
        # - https://github.com/swiftlang/llvm-project/blob/swift-$swiftVersion-RELEASE/lldb/source/Plugins/Language/Swift/CMakeLists.txt
        # - https://github.com/swiftlang/llvm-project/blob/swift-$swiftVersion-RELEASE/lldb/source/Plugins/LanguageRuntime/Swift/CMakeLists.txt
        # - https://github.com/swiftlang/llvm-project/blob/swift-$swiftVersion-RELEASE/lldb/source/Symbol/CMakeLists.txt
        # - https://github.com/swiftlang/swift/blob/swift-$swiftVersion-RELEASE/SwiftCompilerSources/CMakeLists.txt
        declare -a swiftLibs=(
          libswiftAST
          libswiftASTSectionImporter
          libswiftBasic
          libswiftClangImporter
          libswiftFrontend
          libswiftIDE
          libswiftParse
          libswiftRemoteAST
          libswiftRemoteInspection
          libswiftSIL
          libswiftSILOptimizer
          libswiftSerialization
        )
        # These are dependencies of the above
        declare -a swiftLibsDeps=(
          lib_CompilerRegexParser
          libswiftAPIDigester
          libswiftASTGen
          libswiftCompilerModules
          libswiftConstExtract
          libswiftDemangling
          libswiftDriver
          libswiftIDEUtilsBridging
          libswiftIRGen
          libswiftLLVMPasses
          libswiftLocalization
          libswiftMacroEvaluation
          libswiftMarkup
          libswiftOption
          libswiftSILGen
          libswiftSema
          libswiftSymbolGraphGen
          swift/host/compiler/lib_Compiler_SwiftLibraryPluginProviderCShims
          swift/host/compiler/lib_Compiler_SwiftSyntaxCShims
          swift/host/lib_SwiftLibraryPluginProviderCShims
          swift/host/lib_SwiftSyntaxCShims
        )
      ''
      + lib.optionalString (lib.versionAtLeast finalAttrs.version "6.3") ''
        swiftLibsDeps+=(
          libnixpkgsStuff
          libswiftBasicSwift
        )
      ''
      + ''
        for swiftLib in "''${swiftLibs[@]}" "''${swiftLibsDeps[@]}"; do
          src=lib/$swiftLib${stdenv.hostPlatform.extensions.staticLibrary}
          dest=$static/lib/$swiftLib${stdenv.hostPlatform.extensions.staticLibrary}
          ninja "$(basename "$src")" # Make sure the static library was built. Some aren’t by default.
          mkdir -p "$(dirname "$dest")"
          cp -v "$src" "$dest"
        done
        # swiftCompilerStub is actually just an object file
        cp SwiftCompilerSources/CMakeFiles/swiftCompilerStub.dir/stubs.cpp.o "$static/lib/stubs.cpp.o"
      ''
    );

  postFixup =
    # The Swift fork of LLDB needs several internal headers and build artifacts. These are copied in `postFixup` instead
    # of in `postInstall` to prevent the multiple outputs hook from moving them to $dev. We don’t want them in
    # $dev to keep the closure size down when using `swiftc` outside of buidling LLDB.
    lib.optionalString withStaticLibsForLLDB ''
      staticLibExt=${stdenv.hostPlatform.extensions.staticLibrary}
      sharedLibExt=${stdenv.hostPlatform.extensions.sharedLibrary}

      stdlibLibPath=${lib.escapeShellArg (lib.getLib stdlib)}
      stdlibDevPath=${lib.escapeShellArg (lib.getDev stdlib)}
      stdlibIncPath=${lib.escapeShellArg (lib.getInclude stdlib)}

      swiftcLibPath=''${!outputLib}
      swiftcDevPath=$static
      swiftcIncPath=''${!outputInclude}

      swiftBinaryDir=''${!outputBin}
      swiftIncludeDirs=$swiftcIncPath/include\;$stdlibIncPath/lib\;$stdlibIncPath/include\;$static/include
      swiftLibraryDirs=$swiftcDevPath/lib\;$swiftcLibPath/lib\;$stdlibLibPath/lib\;$stdlibDevPath/lib/swift/${swiftPlatform}

      swiftArch=${stdenv.hostPlatform.swift.arch}
      swiftPlatform=${stdenv.hostPlatform.swift.platform}

      buildDir=$NIX_BUILD_TOP/$sourceRoot/build
      buildType=''${cmakeBuildType:-Release}

      # Some headers reference headers from the source tree, so copy all of them. This has to be done in `postFixup`
      # instead of `postInstall` to prevent the multiple outputs hook from moving them to $dev.
      cp -rv include "$static" # For generated config headers.

      # When the store is on a case-insensitive filesystem, which is currently the default on Darwin for both the old
      # and the new installers, this header will conflict with `$static/include/swift/Bridging`.
      mv "$static/include/swift/bridging" "$static/include/swift/bridging.h"

      while IFS= read -d "" f; do
        # Don’t copy build products. Only copy headers from the original source tree.
        if [[ ! "$f" =~ \.\./build ]]; then
          dest=$static/''${f#../}
          mkdir -p "$(dirname "$dest")"
          cp -v "$f" "$dest"
        fi
      done < <(find .. \( -name '*.def' -o -name '*.h' \) -print0)

      # Fix up any references to `swift/bridging`, which was renamed above.
      while IFS= read -d "" f; do
        substituteInPlace "$f" --replace-fail 'swift/bridging' 'swift/bridging.h'
      done < <(grep -rlz 'include.*swift/bridging' "$static")

      # Copy the Swift CMake config but fix it up to point to the store instead of to the source folder.
      # This also has to be done here to avoid having them moved to $dev.
      mkdir -p "$static/lib/cmake/modules"
      cp -rv lib/cmake/swift "$static/lib/cmake"

      # Clean up the config paths and drop the main source location (because it references the build folder).
      # The `find_package` is because our Swift builds against an external swift-cmark, which dependents
      # need to be able to find and use as well. Otherwise, they try to link liblibcmark-gfm, which is wrong.
      sed -i "$static/lib/cmake/swift/SwiftConfig.cmake" \
        -e '1i find_package(cmark-gfm)' \
        -e "2i set(SWIFT_STDLIB_DIR \"$stdlibLibPath/lib\")" \
        -e '/SWIFT_MAIN_SRC_DIR/d' \
        -e "/SWIFT_BINARY_DIR /c set(SWIFT_BINARY_DIR \"$swiftBinaryDir\")" \
        -e "/SWIFT_INCLUDE_DIR /c set(SWIFT_INCLUDE_DIR \"$swiftIncludeDirs\")" \
        -e "/SWIFT_INCLUDE_DIRS /c set(SWIFT_INCLUDE_DIRS \"$swiftIncludeDirs\")" \
        -e "/SWIFT_LIBRARY_DIR /c set(SWIFT_LIBRARY_DIR \"$swiftLibraryDirs\")" \
        -e "/SWIFT_LIBRARY_DIRS /c set(SWIFT_LIBRARY_DIRS \"$swiftLibraryDirs\")" \
        -e "/SWIFT_CMAKE_DIR /c set(SWIFT_CMAKE_DIR \"$static/lib/cmake/modules\")" \
        -e "/include(\"''${NIX_BUILD_TOP//\//\\\/}/c include(\"$static/lib/cmake/swift/SwiftExports.cmake\")"

      # Change exports to point to the locations in the store. This is a ugly because the exports could be in
      # one of several outputs belong to different derivations.
      sed -i "$static/lib/cmake/swift/SwiftExports.cmake" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/swift/$swiftPlatform/$swiftArch/\(.*$sharedLibExt\)\"|IMPORTED_LOCATION_''${buildType^^} \"$stdlibLibPath/lib/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/swift/$swiftPlatform/$swiftArch/\(.*$staticLibExt\)\"|IMPORTED_LOCATION_''${buildType^^} \"$stdlibDevPath//lib/swift/${swiftPlatform}/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/\(swift-[^/]*\)/$swiftPlatform/$swiftArch/\([^/\"]*\)\"|IMPORTED_LOCATION_''${buildType^^} \"$stdlibLibPath/lib/\1/\2\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/swift/host/\(.*$sharedLibExt\)\"|IMPORTED_LOCATION_''${buildType^^} \"$swiftcLibPath/lib/swift/host/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/swift/host/\(.*$staticLibExt\)\"|IMPORTED_LOCATION_''${buildType^^} \"$swiftcDevPath/lib/swift/host/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/\(lib_Internal[^/\"]*\)\"|IMPORTED_LOCATION_''${buildType^^} \"$swiftcLibPath/lib/swift/host/compiler/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/\(.*$sharedLibExt\)\"|IMPORTED_LOCATION_''${buildType^^} \"$swiftcLibPath/lib/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/\(.*.framework/[^\"]*\)\"|IMPORTED_LOCATION_''${buildType^^} \"$swiftcLibPath/lib/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/lib/\(.*$staticLibExt\)\"|IMPORTED_LOCATION_''${buildType^^} \"$swiftcDevPath/lib/\1\"|g" \
        -e "s|IMPORTED_LOCATION_''${buildType^^} \"$buildDir/bin/\([^/\"]*\)\"|IMPORTED_LOCATION_''${buildType^^} \"$swiftBinaryDir/bin/\1\"|g" \
        -e "s|IMPORTED_OBJECTS_''${buildType^^} \"$buildDir/.*/\([^/\"]*.o\)\"|IMPORTED_OBJECTS_''${buildType^^} \"$swiftcDevPath/lib\/\1\"|g" \
        -e "/INTERFACE_INCLUDE_DIRECTORIES/c INTERFACE_INCLUDE_DIRECTORIES \"$swiftIncludeDirs\"" \
        -e "/INTERFACE_LINK_DIRECTORIES/c INTERFACE_LINK_DIRECTORIES \"$swiftLibraryDirs\""

      # Copy SwiftAddCustomCommandTarget and its required support module (SwiftUtils), which is needed by LLDB.
      cp -v ../cmake/modules/SwiftUtils.cmake "$static/lib/cmake/modules/SwiftUtils.cmake"
      cp -v ../cmake/modules/SwiftAddCustomCommandTarget.cmake "$static/lib/cmake/modules/SwiftAddCustomCommandTarget.cmake"
    '';

  passthru.supportsMacros = bootstrapStage >= 1;

  __structuredAttrs = true;

  meta = {
    description = "Swift Programming Language";
    homepage = "https://github.com/swiftlang/swift";
    mainProgram = "swiftc";
    platforms = lib.platforms.darwin ++ lib.platforms.linux;
    badPlatforms = [ lib.systems.inspect.patterns.is32bit ];
    license = lib.licenses.asl20;
    teams = [ lib.teams.swift ];
  };
})
