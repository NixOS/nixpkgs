{
  lib,
  fetchFromGitHub,
  ocamlPackages,
  makeWrapper,
  binutils,
  gcc,
  llvmPackages,
  pkgsCross,
  runCommand,
  testers,
}:

let
  aarch64 = pkgsCross.aarch64-multiplatform;
  inherit (pkgsCross.wasi32) wasilibc;
  tools = [
    binutils
    aarch64.buildPackages.binutils-unwrapped
    llvmPackages.clang-unwrapped
    llvmPackages.llvm
  ];
  toolPath = lib.makeBinPath (
    tools
    ++ [
      gcc
      aarch64.stdenv.cc
    ]
  );
in
ocamlPackages.buildDunePackage (finalAttrs: {
  __structuredAttrs = true;
  pname = "kambrc";
  version = "0.8.0";
  dunePackages = [ "kambr" ];
  minimalOCamlVersion = "5.1";

  src = fetchFromGitHub {
    owner = "overyonder";
    repo = "kambr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VSU61FrsyIYToXaJgEA/vMbIGv6Mc20DMeoneLdXZlA=";
  };

  nativeBuildInputs = [
    makeWrapper
    ocamlPackages.menhir
  ];
  buildInputs = [ ocamlPackages.ppx_deriving ];

  separateDebugInfo = true;

  preBuild = ''
    export XDG_CACHE_HOME="$TMPDIR"
  '';

  doCheck = true;
  nativeCheckInputs = tools;
  postCheck = ''
    dune build -p kambr -j "$NIX_BUILD_CORES" @runtest-native @runtest-wasm
  '';

  postFixup = ''
    wrapProgram "$out/bin/kambrc" \
      --prefix PATH : ${toolPath} \
      --set-default KAMBR_WASM_CFLAGS "-isystem ${wasilibc.dev}${wasilibc.incdir}"
  '';

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };

    backends = runCommand "kambrc-backends" { nativeBuildInputs = [ finalAttrs.finalPackage ]; } ''
      mkdir "$out"
      for target in x86-sse2 x86-avx2 x86-avx512 aarch64-neon wasm-simd128; do
        kambrc --verify-native --target "$target" -o "$out/$target.o" ${finalAttrs.src}/demo/safe-root/safe_root.kambr
        kambrc --emit-obj --target "$target" -o "$out/$target-main.o" ${finalAttrs.src}/test/abi/process_arguments.kambr
      done
    '';
  };

  meta = {
    description = "Compiler for the Kambr SIMD programming language";
    homepage = "https://kambr.over-yonder.tech";
    changelog = "https://github.com/overyonder/kambr/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.unfreeRedistributable; # MIT-SLOP
    maintainers = with lib.maintainers; [ kaistarkk ];
    mainProgram = "kambrc";
    platforms = [ "x86_64-linux" ];
  };
})
