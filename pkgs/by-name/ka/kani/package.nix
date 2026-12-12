{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromGitHub,
  fetchpatch,
  linkFarm,
  makeWrapper,
  cbmc,
  kissat,
  versionCheckHook,
  callPackage,
  writeShellScriptBin,
  makeRustPlatform,
  # Or the nightly Kani pins, with rust-src and rustc-dev (e.g. from rust-overlay).
  kaniRustToolchain ? callPackage ./toolchain.nix { rustPackages = rustPackages_1_100; },
}:

let
  rustPlatform = makeRustPlatform {
    rustc = kaniRustToolchain;
    cargo = kaniRustToolchain;
  };

  # goto-cc preprocesses Kani's C library by running the program `gcc` from PATH: CBMC defaults to
  # `gcc` for `goto-cc`, and Kani does not pass `--native-compiler`. The Darwin stdenv provides only
  # clang (`cc`, `clang`), so this shim runs stdenv's C compiler under the name `gcc`.
  gccShim = writeShellScriptBin "gcc" ''
    exec ${stdenv.cc}/bin/cc "$@"
  '';
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kani";
  # The last commit before Kani moved to a rustc 1.101 nightly. Kani builds only with the nightly
  # it pins or the stable rustc branched just after it, so update rustc and Kani together.
  version = "0.68.0-unstable-2026-10-12";

  src = fetchFromGitHub {
    owner = "model-checking";
    repo = "kani";
    rev = "a52785a9c3ca12cbf2512dc651440b627ce8792a";
    hash = "sha256-LYFs3jTJU+3/TLB7Cirqa55jFGXaH5a5B98UwY87LpY=";
    # For the `charon` submodule: only the `llbc` feature (off) uses it, but it is a workspace
    # member, so cargo reads its manifest.
    fetchSubmodules = true;
  };

  cargoHash = "sha256-m292+dae7gUYmP2QUzJl/RtfMSbLEJIWT2F4AwbkfZA=";

  # For stable rustc only: with Kani's pinned nightly, set `patches = [ ]`.
  patches = [
    # Backported from Kani: rustc 1.100 groups `use a::{b, c}` into one HIR item
    # (rust-lang/rust#161349).
    (fetchpatch {
      name = "kani-resolve-use-tree.patch";
      url = "https://github.com/model-checking/kani/commit/08c1e7ca1bf9b3d988a7a2fe2b0a2034609a5d0f.patch";
      includes = [ "kani-compiler/src/kani_middle/resolve.rs" ];
      hash = "sha256-+7+6FUefmQuZmOXhbmhIPomYsCmQmqHVXVwxAOlU4EY=";
    })
  ];

  # kani-compiler takes its sysroot from the librustc_driver it loads, which has no standard
  # library sources; cargo looks for them in the host sysroot for `-Z build-std`. Kani rebuilds the
  # standard library, so its dependencies are vendored too.
  postPatch = ''
    substituteInPlace tools/build-kani/src/sysroot.rs \
      --replace-fail '"host.rustflags=[\"--cfg=kani\", \"--cfg=kani_sysroot\"]"' \
        '"host.rustflags=[\"--cfg=kani\", \"--cfg=kani_sysroot\", \"--sysroot=${kaniRustToolchain}\"]"'
    cp -rn ${kaniRustToolchain}/lib/rustlib/src/rust/library/vendor/. "$cargoDepsCopy/source-registry-0/"
  '';

  nativeBuildInputs = [ makeWrapper ];

  # librustc_driver links the shared LLVM, as in clippy.
  buildInputs = lib.optional (kaniRustToolchain ? llvm) kaniRustToolchain.llvm;

  env = {
    # kani-compiler is a rustc driver (`#![feature(rustc_private)]`), and Kani builds its
    # libraries with `-Z build-std`.
    RUSTC_BOOTSTRAP = 1;
    # kani-compiler's build script adds $RUSTUP_HOME/toolchains/$RUSTUP_TOOLCHAIN/lib to its rpath.
    RUSTUP_HOME = linkFarm "kani-rustup-home" {
      "toolchains/${kaniRustToolchain.version}" = kaniRustToolchain;
    };
    RUSTUP_TOOLCHAIN = kaniRustToolchain.version;
  };

  # Builds kani-driver and kani-compiler, then Kani's libraries and std with kani-compiler, and
  # kani-cov, as Kani's release bundle does.
  buildPhase = ''
    runHook preBuild
    export CARGO_BUILD_JOBS=$NIX_BUILD_CORES
    cargo build-dev --release
    cargo build --release -p kani-cov
    runHook postBuild
  '';

  # Kani's test suites need its test submodules and compiletest harness.
  doCheck = false;

  # Laid out as Kani's release bundle, which kani-driver expects next to its own bin/.
  installPhase = ''
    runHook preInstall

    base=$out/libexec/kani-${finalAttrs.version}
    mkdir -p $base/bin $base/library $out/bin
    cp target/kani/bin/kani-driver target/kani/bin/kani-compiler target/release/kani-cov $base/bin/
    cp -r target/kani/lib target/kani/playback target/kani/no_core $base/
    cp -r library/kani library/kani_macros library/std $base/library/
    printf %s "$RUSTUP_TOOLCHAIN" >$base/rust-toolchain-version
    ln -s ${kaniRustToolchain} $base/toolchain
    ln -s $base/bin/kani-cov $out/bin/kani-cov

    # kani-driver picks its mode from the name it runs under. goto-cc preprocesses Kani's C
    # library with the C compiler.
    for name in kani cargo-kani; do
      makeWrapper $base/bin/kani-driver $out/bin/$name \
        --argv0 $name \
        --set RUSTC_BOOTSTRAP 1 \
        --prefix PATH : ${
          lib.makeBinPath (
            [
              kaniRustToolchain
              cbmc
              kissat
              stdenv.cc
            ]
            ++ lib.optional stdenv.cc.isClang gccShim
          )
        }
    done

    runHook postInstall
  '';

  # The rlibs in the sysroots carry rustc metadata, which stripping would remove.
  dontStrip = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/kani";
  # `kani --version` prints the version in Cargo.toml.
  preVersionCheck = ''
    version=${lib.head (lib.splitString "-" finalAttrs.version)}
  '';
  doInstallCheck = true;

  passthru.tests.proofs = callPackage ./tests.nix { kani = finalAttrs.finalPackage; };

  meta = {
    description = "Bit-precise model checker for Rust";
    homepage = "https://github.com/model-checking/kani";
    changelog = "https://github.com/model-checking/kani/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ princemachiavelli ];
    mainProgram = "cargo-kani";
    # The platforms Kani publishes releases for (and nixpkgs still supports).
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
