# FEX's x86 emulator DLLs for ARM64 Wine, installed to lib/wine/aarch64-windows next to
# Wine's own DLLs, for Wine to take as an input:
#   libarm64ecfex.dll  x86_64 programs (ARM64EC), in place of Windows' xtajit64.dll
#   libwow64fex.dll    32-bit x86 programs (WoW64), in place of Windows' xtajit.dll
# FEX is configured once per target with its own MinGW toolchain file, as its CI does
# with llvm-mingw. nixpkgs' cross-compilation setup has no ARM64EC platform, so the
# arm64ec-w64-mingw32-* and aarch64-w64-mingw32-* tools that file expects are small
# wrappers around nixpkgs' clang, lld and LLVM tools, and the runtimes the DLLs link
# statically are built below. FEX's Unix side library is left out: it only wraps Linux
# prctl calls, and the DLLs work without it.
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchpatch,
  writeShellScriptBin,
  symlinkJoin,
  cmake,
  ninja,
  python3,
  llvmPackages,
  pkgsCross,
  nix-update-script,
}:

let
  mingw = pkgsCross.mingw-ucrt-aarch64.windows;
  # MinGW-w64's headers (they serve every architecture), and its source for the .def
  # files of the import libraries
  mingwHeaders = mingw.mingw_w64_headers;
  mingwSrc = mingw.mingw_w64.src;

  cc = llvmPackages.clang-unwrapped;
  tools = llvmPackages.bintools-unwrapped;

  # Each target, with the FEX CMake target that builds its DLL
  targets = {
    "aarch64-w64-mingw32" = "wow64fex";
    "arm64ec-w64-mingw32" = "arm64ecfex";
  };

  # Each target, with its machine name for llvm-dlltool
  machines = {
    "aarch64-w64-mingw32" = "arm64";
    "arm64ec-w64-mingw32" = "arm64ec";
  };

  # Settings every CMake run of the runtimes shares: cross-compile to Windows with the
  # unwrapped clang, and only build static libraries in configure checks, since nothing
  # can be linked without a C runtime
  runtimesCmakeFlags = triple: [
    "-GNinja"
    "-DCMAKE_BUILD_TYPE=Release"
    "-DCMAKE_SYSTEM_NAME=Windows"
    "-DCMAKE_C_COMPILER=${cc}/bin/clang"
    "-DCMAKE_CXX_COMPILER=${cc}/bin/clang++"
    "-DCMAKE_ASM_COMPILER=${cc}/bin/clang"
    "-DCMAKE_C_COMPILER_TARGET=${triple}"
    "-DCMAKE_CXX_COMPILER_TARGET=${triple}"
    "-DCMAKE_ASM_COMPILER_TARGET=${triple}"
    "-DCMAKE_AR=${tools}/bin/llvm-ar"
    "-DCMAKE_RANLIB=${tools}/bin/llvm-ranlib"
    "-DCMAKE_C_COMPILER_WORKS=TRUE"
    "-DCMAKE_CXX_COMPILER_WORKS=TRUE"
    "-DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY"
    "-DCMAKE_INSTALL_PREFIX=${placeholder "out"}/${triple}"
  ];

  # Compiler flags, kept out of runtimesCmakeFlags so the shell expands $NIX_BUILD_TOP:
  # libc++abi's messages embed source paths through __FILE__, and mapping the build
  # directory to a fixed one keeps the DLLs reproducible
  runtimesCFlags = "-isystem ${mingwHeaders}/include -ffile-prefix-map=$NIX_BUILD_TOP=/build";

  buildRuntimes = triple: machine: ''
    cmake -S compiler-rt/lib/builtins -B build-builtins-${triple} ${lib.escapeShellArgs (runtimesCmakeFlags triple)} \
      "-DCMAKE_C_FLAGS=${runtimesCFlags}" \
      "-DCMAKE_CXX_FLAGS=${runtimesCFlags}" \
      -DCOMPILER_RT_DEFAULT_TARGET_ONLY=TRUE \
      -DCOMPILER_RT_USE_BUILTINS_LIBRARY=TRUE \
      -DCOMPILER_RT_BUILD_BUILTINS=TRUE \
      -DCOMPILER_RT_INSTALL_LIBRARY_DIR=$out/${triple}/lib
    ninja -C build-builtins-${triple}

    cmake -S runtimes -B build-runtimes-${triple} ${lib.escapeShellArgs (runtimesCmakeFlags triple)} \
      "-DCMAKE_C_FLAGS=${runtimesCFlags}" \
      "-DCMAKE_CXX_FLAGS=${runtimesCFlags}" \
      -DLLVM_ENABLE_RUNTIMES="libunwind;libcxxabi;libcxx" \
      -DLIBUNWIND_USE_COMPILER_RT=TRUE \
      -DLIBUNWIND_ENABLE_SHARED=FALSE \
      -DLIBCXXABI_USE_COMPILER_RT=TRUE \
      -DLIBCXXABI_USE_LLVM_UNWINDER=TRUE \
      -DLIBCXXABI_ENABLE_SHARED=FALSE \
      -DLIBCXX_USE_COMPILER_RT=TRUE \
      -DLIBCXX_ENABLE_SHARED=FALSE \
      -DLIBCXX_ENABLE_STATIC_ABI_LIBRARY=TRUE \
      -DLIBCXX_CXX_ABI=libcxxabi \
      -DLIBCXX_HAS_WIN32_THREAD_API=TRUE \
      -DLIBCXX_INCLUDE_TESTS=FALSE \
      -DLIBCXX_INCLUDE_BENCHMARKS=FALSE \
      -DLIBCXX_INSTALL_MODULES=FALSE \
      -DLIBCXX_ENABLE_ABI_LINKER_SCRIPT=FALSE
    ninja -C build-runtimes-${triple}

    # Import libraries, as mingw-w64-crt's Makefile builds them: each .def through
    # llvm-dlltool (.def.in first through the preprocessor), and the umbrella libraries
    # merged from the api-ms-win-* ones by their .mri scripts
    mkdir -p implibs-${triple}
    implib() {
      local def=$common/$1.def
      if [ -f $def.in ]; then
        ${cc}/bin/clang --target=${triple} -E -P -x c -Wp,-w -I mingw/mingw-w64-crt/def-include $def.in > implibs-${triple}/$1.def
        def=implibs-${triple}/$1.def
      fi
      ${tools}/bin/llvm-dlltool -m ${machine} -k -d $def -l implibs-${triple}/lib$1.a
    }
    implib ntdll
    for mri in mincore synchronization; do
      for lib in $(sed -n 's/^ADDLIB lib\(.*\)\.a$/\1/p' $common/$mri.mri); do implib $lib; done
      (cd implibs-${triple} && ${tools}/bin/llvm-ar -M < ../$common/$mri.mri)
    done
  '';

  installRuntimes = triple: ''
    ninja -C build-builtins-${triple} install
    ninja -C build-runtimes-${triple} install
    install -Dm644 -t $out/${triple}/lib implibs-${triple}/lib{ntdll,mincore,synchronization}.a
  '';

  # What FEX's Windows DLLs link statically, for each target under $out/<triple>:
  # compiler-rt's builtins, libunwind, libc++abi and libc++, built from LLVM's own
  # source with nixpkgs' clang and the flags llvm-mingw uses, and the import libraries
  # the DLLs link (ntdll, mincore, synchronization), generated from MinGW-w64's .def
  # files as its CRT build does. Static libraries only: nothing is linked, so no MinGW
  # C runtime is needed, just MinGW-w64's headers.
  runtimes = stdenvNoCC.mkDerivation {
    pname = "fex-runtimes";
    inherit (cc) version;

    src = llvmPackages.llvm.monorepoSrc;

    nativeBuildInputs = [
      cmake
      ninja
      python3
    ];

    strictDeps = true;
    __structuredAttrs = true;

    dontUseCmakeConfigure = true;

    buildPhase = ''
      runHook preBuild
      mkdir -p mingw
      tar -xf ${mingwSrc} -C mingw --strip-components=1
      common=mingw/mingw-w64-crt/lib-common
      ${lib.concatStrings (lib.mapAttrsToList buildRuntimes machines)}
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      ${lib.concatMapStrings installRuntimes (lib.attrNames machines)}
      # winpthreads' headers, for FEX's sched.h and pthread.h (headers only)
      mkdir -p $out/include
      cp -r mingw/mingw-w64-libraries/winpthreads/include/. $out/include/
      runHook postInstall
    '';

    meta = {
      description = "compiler-rt builtins, libunwind, libc++abi, libc++ and import libraries for FEX's aarch64 and ARM64EC Windows DLLs";
      license = llvmPackages.libcxx.meta.license;
      platforms = [ "aarch64-darwin" ];
    };
  };

  # The tool names FEX's Data/CMake/toolchain_mingw.cmake expects for MINGW_TRIPLE
  toolchain =
    triple:
    let
      rt = "${runtimes}/${triple}";
      cHeaders = "-isystem ${mingwHeaders}/include -isystem ${runtimes}/include";
      link = "-fuse-ld=lld --ld-path=${llvmPackages.lld}/bin/ld.lld -L${rt}/lib -rtlib=compiler-rt -unwindlib=libunwind";
    in
    symlinkJoin {
      name = "${triple}-toolchain";
      paths = [
        (writeShellScriptBin "${triple}-clang" ''
          exec ${cc}/bin/clang --target=${triple} ${cHeaders} ${link} "$@"
        '')
        (writeShellScriptBin "${triple}-clang++" ''
          exec ${cc}/bin/clang++ --target=${triple} -stdlib=libc++ -nostdinc++ \
            -isystem ${rt}/include/c++/v1 ${cHeaders} ${link} "$@"
        '')
        (writeShellScriptBin "${triple}-ar" ''exec ${tools}/bin/llvm-ar "$@"'')
        (writeShellScriptBin "${triple}-ranlib" ''exec ${tools}/bin/llvm-ranlib "$@"'')
        (writeShellScriptBin "${triple}-dlltool" ''
          exec ${tools}/bin/llvm-dlltool -m ${machines.${triple}} "$@"
        '')
        (writeShellScriptBin "${triple}-windres" ''
          exec ${tools}/bin/llvm-windres --target=${triple} -I${mingwHeaders}/include "$@"
        '')
      ];
    };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "fex-dlls";
  version = "2611.1";

  src = fetchFromGitHub {
    owner = "FEX-Emu";
    repo = "FEX";
    tag = "FEX-${finalAttrs.version}";
    hash = "sha256-+0h3cpHgLhkOZpp1IYF5fNWfgIoZ4vKGzNmctXAfzAI=";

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

  # From FEX's main branch after 2611.1, until the next release has them
  patches = [
    # WOW64: Enable AVX support. 2611.1 still turns AVX off for 32-bit programs; this
    # passes the YMM registers through the XState area Wine 11.23 added
    (fetchpatch {
      url = "https://github.com/FEX-Emu/FEX/commit/5009290f7b3d9e4c806c4a264fc03479c0914d9d.patch";
      hash = "sha256-ln0/TihxA6zxomnI7njCKrYpyOmcGku0/Yug2sQomfQ=";
    })
    # WINE: Fixes race on TerminateProcess. Wine's SIGQUIT could kill threads while
    # they held FEX's locks
    (fetchpatch {
      url = "https://github.com/FEX-Emu/FEX/commit/71444c94bf15460350bd06a4654bd03a1007a0b0.patch";
      hash = "sha256-8XyS2ihO9awxMKC7fPNXxTdGfhu6fSucSSplhLlangw=";
    })
    # Wow64: Fixes incorrect zext on syscalls. Some syscalls, Unix calls in
    # particular, returned garbage in the upper bits (FEX issue #6145)
    (fetchpatch {
      url = "https://github.com/FEX-Emu/FEX/commit/07a51e7f6b28314647d9a58553d4ff073276960c.patch";
      hash = "sha256-VEfI4FXzZKRhZrwWKDgzKzdkFi664znGaLQ0o5q8HzQ=";
    })
    # Fixes allocator bug. Three files used the wrong fmt::format and so the wrong
    # allocator
    (fetchpatch {
      url = "https://github.com/FEX-Emu/FEX/commit/14a01eff70a98b16c1b36be316352ad3d3d99ceb.patch";
      hash = "sha256-v9kBCaLAHnnfw9xBIm+XAqNHhuQafVklmrHkoWgLT/E=";
    })
  ];

  nativeBuildInputs = [
    cmake
    ninja
    python3
  ];

  # FEX links its DLLs with -nostdlib and its own CRT, which covers what llvm-mingw's
  # libc++ needs. This libc++ also imports these two from the ucrt (in its number
  # formatting), so add them to FEX's CRT; the "C" locale is the only one. FEX asks
  # the compiler where libgcc is (-print-libgcc-file-name), which for this clang would
  # point into its own resource directory; LIBGCC_FILE names the target's builtins
  postPatch = ''
    substituteInPlace FEXCore/include/git_version.h.in \
      --replace-fail "@GIT_HASH_ARRAY@" "" \
      --replace-fail "@GIT_DESCRIBE_STRING@" "FEX-${finalAttrs.version}"

    substituteInPlace Source/Windows/CMakeLists.txt --replace-fail \
      "\''${CMAKE_CXX_COMPILER} \''${CXX_FLAGS_LIST} -print-libgcc-file-name" \
      "echo \''${LIBGCC_FILE}"

    cat >> Source/Windows/Common/CRT/String.cpp <<'EOF'

    DLLEXPORT_FUNC(int, _isdigit_l, (int C, _locale_t)) {
      return C >= '0' && C <= '9';
    }

    DLLEXPORT_FUNC(int, _isxdigit_l, (int C, _locale_t)) {
      return (C >= '0' && C <= '9') || (C >= 'a' && C <= 'f') || (C >= 'A' && C <= 'F');
    }
    EOF
  '';

  strictDeps = true;
  __structuredAttrs = true;

  dontUseCmakeConfigure = true;

  # Flags from FEX's .github/workflows/wine_build, shared by both targets
  cmakeFlags = [
    "-GNinja"
    (lib.cmakeFeature "CMAKE_BUILD_TYPE" "Release")
    "-DCMAKE_TOOLCHAIN_FILE=Data/CMake/toolchain_mingw.cmake"
    # There is no MinGW C runtime or import libraries to link test programs against,
    # so CMake's checks build static libraries; the DLLs link -nostdlib against FEX's
    # own CRT and the runtimes
    (lib.cmakeFeature "CMAKE_TRY_COMPILE_TARGET_TYPE" "STATIC_LIBRARY")
    # CMake's C++20 module scan runs clang-scan-deps without the wrapper's include
    # paths, and FEX uses no modules
    (lib.cmakeBool "CMAKE_CXX_SCAN_FOR_MODULES" false)
    (lib.cmakeBool "FMT_MODULE" false)
    # The source has no .git to read these from
    (lib.cmakeFeature "OVERRIDE_VERSION" "FEX-${finalAttrs.version}")
    (lib.cmakeBool "BUILD_TESTING" false)
    (lib.cmakeBool "ENABLE_LTO" false)
    (lib.cmakeBool "ENABLE_ASSERTIONS" false)
    (lib.cmakeBool "ENABLE_JEMALLOC_GLIBC_ALLOC" false)
    (lib.cmakeFeature "TUNE_ARCH" "generic")
    (lib.cmakeFeature "TUNE_CPU" "none")
    (lib.cmakeBool "RANGES_NATIVE" false)
  ];

  # Only the DLLs, which link FEXCore statically; the standalone libFEXCore.dll and
  # tools would need MinGW's C runtime and import libraries
  buildPhase = ''
    runHook preBuild
  ''
  + lib.concatStrings (
    lib.mapAttrsToList (triple: dll: ''
      PATH=${toolchain triple}/bin:$PATH cmake -S . -B build-${triple} "''${cmakeFlags[@]}" \
        -DMINGW_TRIPLE=${triple} \
        -DCMAKE_AR=${tools}/bin/llvm-ar \
        -DCMAKE_RANLIB=${tools}/bin/llvm-ranlib \
        -DLIBGCC_FILE=$(echo ${runtimes}/${triple}/lib/libclang_rt.builtins-*.a)
      PATH=${toolchain triple}/bin:$PATH ninja -C build-${triple} ${dll}
    '') targets
  )
  + ''
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 -t $out/lib/wine/aarch64-windows \
      ${lib.concatMapStringsSep " " (dll: "build-*/Bin/lib${dll}.dll") (lib.attrValues targets)}
    runHook postInstall
  '';

  passthru = {
    inherit runtimes;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^FEX-(\\d+(?:\\.\\d+)?)$"
      ];
    };
  };

  meta = {
    description = "FEX x86 emulator DLLs for ARM64 Wine (libarm64ecfex.dll and libwow64fex.dll)";
    homepage = "https://fex-emu.com/";
    changelog = "https://github.com/FEX-Emu/FEX/releases/tag/FEX-${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    maintainers = with lib.maintainers; [ fractuscontext ];
    platforms = [ "aarch64-darwin" ];
  };
})
