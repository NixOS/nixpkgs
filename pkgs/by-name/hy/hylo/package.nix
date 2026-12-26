{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchSwiftPMDeps,
  swift,
  swiftpm,
  makeWrapper,
  pkg-config,
  writeTextDir,
  clang,
  llvmPackages_23,
  swift-corelibs-foundation,
  swift-corelibs-libdispatch,
  swift-foundation,
  swift-foundation-icu,
  nix-update-script,
}:

let
  llvm = llvmPackages_23.llvm;

  # The non-Swift-overlay part of libdispatch (libdispatch and libBlocksRuntime).
  libdispatch = swift-corelibs-libdispatch.override { useSwift = false; };

  # Nixpkgs' LLVM does not ship a `llvm.pc`, but Swifty-LLVM's `llvmc`
  # system library asks SwiftPM for it via pkg-config.
  llvmPc = writeTextDir "lib/pkgconfig/llvm.pc" ''
    prefix=${llvm}
    libdir=${llvm.lib}/lib
    includedir=${llvm.dev}/include

    Name: llvm
    Description: LLVM
    Version: ${llvm.version}
    Libs: -L''${libdir} -lLLVM
    Cflags: -I''${includedir}
  '';

  # The Swift runtime libraries used by `hc` are not on the rpath that SwiftPM
  # emits, and the Swift setup hook only rewrites the toolchain rpath.
  swiftRuntime = lib.makeLibraryPath [
    swift-corelibs-foundation
    swift-corelibs-libdispatch
    libdispatch
    swift-foundation
    swift-foundation-icu
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hylo";
  version = "0.0.10";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hylo-lang";
    repo = "hylo-new";
    rev = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-zmqclUsAwsVLMsrsHE1FOSLDfUKf3XGctQSry2dEK+E=";
  };

  # Upstream hardcodes the version to "development" in tagged sources.
  postPatch = ''
    substituteInPlace Sources/hc/Version.swift \
      --replace-fail '"development"' '"${finalAttrs.version}"'
  '';

  nativeBuildInputs = [
    swift
    swiftpm
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    llvm
    clang
    swift-corelibs-foundation
    swift-corelibs-libdispatch
    libdispatch
    swift-foundation
    swift-foundation-icu
  ];

  swiftpmDeps = fetchSwiftPMDeps {
    inherit (finalAttrs) pname version src;
    hash = "sha256-W8+9eXaT55hoG9fzrMhusJS6OAll9Z6t5mWMGWmThhY=";
  };

  # Distributable builds must read the standard library from the resource
  # bundle shipped next to the executable, not from the build directory.
  swiftpmFlags = [
    "-Xswiftc"
    "-DUSE_BUNDLED_STANDARD_LIBRARY"
  ];

  # The SwiftPM setup hook puts the toolchain's own SwiftSyntax modules on the
  # compiler's search path. Archivist pins an older swift-syntax, and the host
  # modules shadow it, so build without the hook's flags.
  dontUseSwiftpmBuild = true;

  buildPhase = ''
    runHook preBuild
    swift build \
      -j "$NIX_BUILD_CORES" \
      -c release \
      --disable-sandbox \
      -Xswiftc -DUSE_BUNDLED_STANDARD_LIBRARY
    runHook postBuild
  '';

  preConfigure = ''
    export PKG_CONFIG_PATH=${llvmPc}/lib/pkgconfig''${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}
  '';

  postInstall = ''
    # `hc` locates the standard library beside itself at runtime.
    binPath="$(swiftpmBinPath)"
    for bundle in "$binPath"/Hylo_StandardLibrary.*; do
      if [ -e "$bundle" ]; then
        cp -r "$bundle" "$out/bin/"
      fi
    done

    wrapProgram $out/bin/hc \
      --prefix PATH : ${lib.makeBinPath [ clang ]}
  '';

  postFixup = ''
    for f in $out/bin/.hc-wrapped $out/bin/hylo-demangle; do
      patchelf --add-rpath ${lib.escapeShellArg swiftRuntime} "$f"
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "The Hylo programming language compiler";
    homepage = "https://hylo-lang.org/";
    changelog = "https://github.com/hylo-lang/hylo-new/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "hc";
    maintainers = with lib.maintainers; [ anas ];
    platforms = lib.platforms.linux;
  };
})
