{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromGitHub,
  fetchpatch,
  symlinkJoin,
  linkFarm,
  makeWrapper,
  cbmc,
  kissat,
  versionCheckHook,
  callPackage,
  writeShellScriptBin,
  makeRustPlatform,
  # Instead of rustc 1.100, the nightly that `versionInfo.rev` pins in rust-toolchain.toml, with the
  # rust-src and rustc-dev components (e.g. from rust-overlay).
  rustToolchain ? null,
  versionInfo ? {
    # The last commit before Kani moved to a rustc 1.101 nightly. No release builds with rustc
    # 1.100: 0.68.0 pins nightly-2026-08-21.
    version = "0.68.0-unstable-2026-10-12";
    rev = "a52785a9c3ca12cbf2512dc651440b627ce8792a";
    srcHash = "sha256-LYFs3jTJU+3/TLB7Cirqa55jFGXaH5a5B98UwY87LpY=";
    cargoHash = "sha256-m292+dae7gUYmP2QUzJl/RtfMSbLEJIWT2F4AwbkfZA=";
  },
}:

let
  inherit (versionInfo)
    version
    rev
    srcHash
    cargoHash
    ;

  # goto-cc preprocesses Kani's C library by running the program `gcc` from PATH: CBMC defaults to
  # `gcc` for `goto-cc`, and Kani does not pass `--native-compiler`. The Darwin stdenv provides only
  # clang (`cc`, `clang`), so this shim runs stdenv's C compiler under the name `gcc`.
  gccShim = writeShellScriptBin "gcc" ''
    exec ${stdenv.cc}/bin/cc "$@"
  '';

  # kani-compiler uses rustc's internal APIs, so it builds only against the rustc of the nightly
  # that Kani pins in rust-toolchain.toml, or a stable rustc branched just after it. This Kani pins
  # nightly-2026-09-25, and rustc 1.100 branched on 2026-09-26. Update rustc and Kani together.
  inherit
    (
      if rustToolchain == null then
        rustPackages_1_100
      else
        {
          rustc = rustToolchain;
          cargo = rustToolchain;
          rustPlatform = makeRustPlatform {
            rustc = rustToolchain;
            cargo = rustToolchain;
          };
        }
    )
    rustPlatform
    rustc
    cargo
    ;

  # What Kani's release bundle calls `toolchain/`: the rustc whose librustc_driver kani-compiler
  # links, its cargo, and the standard library sources that Kani recompiles with `-Z build-std`.
  # A rustup-style toolchain is one already.
  toolchain =
    if rustToolchain != null then
      rustToolchain
    else
      symlinkJoin {
        name = "kani-rust-toolchain-${rustc.version}";
        paths = [
          rustc.unwrapped
          cargo
        ];
        postBuild = ''
          mkdir -p $out/lib/rustlib/src/rust
          ln -s ${rustPlatform.rustLibSrc} $out/lib/rustlib/src/rust/library
        '';
      };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kani";
  inherit version;

  src = fetchFromGitHub {
    owner = "model-checking";
    repo = "kani";
    inherit rev;
    hash = srcHash;
    # For the `charon` submodule: only the `llbc` feature (off) uses it, but it is a workspace
    # member, so cargo reads its manifest.
    fetchSubmodules = true;
  };

  patches = lib.optionals (!lib.hasInfix "nightly" rustc.version) [
    # rustc 1.100 keeps `use a::{b, c}` as one HIR item with a tree of imports
    # (rust-lang/rust#161349), which Kani's nightly-2026-09-25 predates. This is the part of the
    # next toolchain upgrade that adapts to it; the rest of that commit needs a newer rustc.
    (fetchpatch {
      name = "kani-resolve-use-tree.patch";
      url = "https://github.com/model-checking/kani/commit/08c1e7ca1bf9b3d988a7a2fe2b0a2034609a5d0f.patch";
      includes = [ "kani-compiler/src/kani_middle/resolve.rs" ];
      hash = "sha256-+7+6FUefmQuZmOXhbmhIPomYsCmQmqHVXVwxAOlU4EY=";
    })
  ];

  # kani-compiler takes its sysroot from the librustc_driver it loads, which has no standard
  # library sources; cargo looks for them in the host sysroot for `-Z build-std`.
  postPatch = ''
    substituteInPlace tools/build-kani/src/sysroot.rs \
      --replace-fail '"host.rustflags=[\"--cfg=kani\", \"--cfg=kani_sysroot\"]"' \
        '"host.rustflags=[\"--cfg=kani\", \"--cfg=kani_sysroot\", \"--sysroot=${toolchain}\"]"'
  '';

  # Kani's dependencies, plus those of the standard library, which Kani rebuilds.
  cargoDeps = symlinkJoin {
    name = "kani-${finalAttrs.version}-vendor";
    paths = [
      (rustPlatform.fetchCargoVendor {
        inherit (finalAttrs) pname version src;
        hash = cargoHash;
      })
    ];
    # A rustup-style toolchain's rust-src vendors them in library/.
    postBuild = ''
      cp -rsn ${
        if rustToolchain != null then
          "${toolchain}/lib/rustlib/src/rust/library/vendor"
        else
          rustPlatform.rustVendorSrc
      }/* $out/source-registry-0/
    '';
  };

  nativeBuildInputs = [ makeWrapper ];

  # librustc_driver links the shared LLVM, as in clippy.
  buildInputs = lib.optional (rustc ? llvm) rustc.llvm;

  env = {
    # kani-compiler is a rustc driver (`#![feature(rustc_private)]`), and Kani builds its
    # libraries with `-Z build-std`.
    RUSTC_BOOTSTRAP = 1;
    # kani-compiler's build script adds $RUSTUP_HOME/toolchains/$RUSTUP_TOOLCHAIN/lib to its rpath.
    RUSTUP_HOME = linkFarm "kani-rustup-home" { "toolchains/${rustc.version}" = toolchain; };
    RUSTUP_TOOLCHAIN = rustc.version;
  };

  # Builds kani-driver and kani-compiler, then Kani's libraries and std with kani-compiler.
  buildPhase = ''
    runHook preBuild
    cargo build-dev --release
    runHook postBuild
  '';

  # Kani's test suites need its test submodules and compiletest harness.
  doCheck = false;

  # Laid out as Kani's release bundle, which kani-driver expects next to its own bin/.
  installPhase = ''
    runHook preInstall

    base=$out/libexec/kani-${finalAttrs.version}
    mkdir -p $base/bin $base/library $out/bin
    cp target/kani/bin/kani-driver target/kani/bin/kani-compiler $base/bin/
    cp -r target/kani/lib target/kani/playback target/kani/no_core $base/
    cp -r library/kani library/kani_macros library/std $base/library/
    printf %s $RUSTUP_TOOLCHAIN >$base/rust-toolchain-version
    ln -s ${toolchain} $base/toolchain

    # kani-driver picks its mode from the name it runs under. goto-cc preprocesses Kani's C
    # library with the C compiler.
    for name in kani cargo-kani; do
      makeWrapper $base/bin/kani-driver $out/bin/$name \
        --argv0 $name \
        --set RUSTC_BOOTSTRAP 1 \
        --prefix PATH : ${
          lib.makeBinPath (
            [
              toolchain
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
