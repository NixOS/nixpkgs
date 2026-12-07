{
  lib,
  stdenv,
  release_version,
  src ? null,
  llvm_meta,
  version,
  monorepoSrc ? null,
  runCommand,
  cmake,
  ninja,
  python3,
  libcxx,
  enableShared ? !stdenv.hostPlatform.isStatic,
  doFakeLibgcc ? stdenv.hostPlatform.useLLVM && !stdenv.hostPlatform.isStatic,
  devExtraCmakeFlags ? [ ],
  getVersionFile,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "libunwind";

  inherit version;

  src =
    if monorepoSrc != null then
      runCommand "libunwind-src-${version}"
        {
          inherit (monorepoSrc) passthru;
          strictDeps = true;
          __structuredAttrs = true;
        }
        ''
          mkdir -p "$out"
          cp -r ${monorepoSrc}/cmake "$out"
          cp -r ${monorepoSrc}/libunwind "$out"
          mkdir -p "$out/libcxx"
          cp -r ${monorepoSrc}/libcxx/cmake "$out/libcxx"
          cp -r ${monorepoSrc}/libcxx/utils "$out/libcxx"
          mkdir -p "$out/llvm"
          cp -r ${monorepoSrc}/llvm/cmake "$out/llvm"
          cp -r ${monorepoSrc}/llvm/utils "$out/llvm"
          cp -r ${monorepoSrc}/runtimes "$out"
        ''
    else
      src;

  sourceRoot = "${finalAttrs.src.name}/runtimes";

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    ninja
    python3
  ];

  strictDeps = true;

  # Android Clang links libunwind by default, even when building libunwind itself.
  env = lib.optionalAttrs (stdenv.hostPlatform.isAndroid && !stdenv.hostPlatform.useAndroidPrebuilt) {
    NIX_CFLAGS_LINK = "--unwindlib=none";
  };

  cmakeFlags = [
    (lib.cmakeBool "LIBUNWIND_ENABLE_SHARED" enableShared)
    (lib.cmakeFeature "LLVM_ENABLE_RUNTIMES" "libunwind")
  ]
  # Build ARM64EC as ARM64X to support applications that want to build for ARM64X. This is supported only by Clang 23+.
  ++
    lib.optionals
      (
        stdenv.hostPlatform.isWindows && stdenv.hostPlatform.isEC && lib.versionAtLeast release_version "23"
      )
      [
        (lib.cmakeFeature "CMAKE_ASM_FLAGS_INIT" "-marm64x")
        (lib.cmakeFeature "CMAKE_C_FLAGS_INIT" "-marm64x")
        (lib.cmakeFeature "CMAKE_CXX_FLAGS_INIT" "-marm64x")
      ]
  ++ devExtraCmakeFlags;

  postInstall =
    lib.optionalString (enableShared && !stdenv.hostPlatform.isDarwin && !stdenv.hostPlatform.isWindows)
      ''
        # libcxxabi wants to link to libunwind_shared.so (?).
        ln -s $out/lib/libunwind.so $out/lib/libunwind_shared.so
      ''
    + lib.optionalString (enableShared && stdenv.hostPlatform.isWindows) ''
      ln -s $out/lib/libunwind.dll.a $out/lib/libunwind_shared.dll.a
    ''
    + lib.optionalString (doFakeLibgcc && !stdenv.hostPlatform.isWindows) ''
      ln -s $out/lib/libunwind.so $out/lib/libgcc_s.so
      ln -s $out/lib/libunwind.so $out/lib/libgcc_s.so.1
    ''
    + lib.optionalString (doFakeLibgcc && stdenv.hostPlatform.isWindows) ''
      ln -s $out/lib/libunwind${lib.optionalString enableShared ".dll"}.a $out/lib/libgcc_s${lib.optionalString enableShared ".dll"}.a
    '';

  __structuredAttrs = true;

  meta = llvm_meta // {
    # Details: https://github.com/llvm/llvm-project/blob/main/libunwind/docs/index.rst
    homepage = "https://clang.llvm.org/docs/Toolchain.html#unwind-library";
    description = "LLVM's unwinder library";
    longDescription = ''
      The unwind library provides a family of _Unwind_* functions implementing
      the language-neutral stack unwinding portion of the Itanium C++ ABI (Level
      I). It is a dependency of the C++ ABI library, and sometimes is a
      dependency of other runtimes.
    '';
  };
})
