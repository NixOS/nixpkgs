{
  lib,
  stdenv,
  rustPackages_1_100,
  _experimental-update-script-combinators,
  cvc5,
  fetchFromGitHub,
  fetchpatch2,
  makeBinaryWrapper,
  gitMinimal,
  pkg-config,
  nix-update-script,
  singular,
  verusfmt,
  versionCheckHook,
  z3,
  zstd,
  withSingular ? false,
}:

let
  # Verus fails to build with rustc versions other than the one in its rust-toolchain.toml
  inherit (rustPackages_1_100) rustPlatform rustc;

  # Verus refuses to run with z3 and cvc5 versions other than those in its external_deps.rs
  z3' = z3.overrideAttrs (prevAttrs: {
    version = "4.16.0";
    src = prevAttrs.src.override { hash = "sha256-DnhX3kxggnFmyYwXEPBsBA1rh4oor1oIJR5TMJk/jvc="; };
  });
  cvc5' = cvc5.overrideAttrs (prevAttrs: {
    version = "1.3.4";
    src = prevAttrs.src.override { hash = "sha256-PZcOArSTyJzyd2DKT8K0aFC4RlVXgTCnkoU0f08KPfY="; };
    patches = [
      # Backported from 1.4.0 so cvc5 1.3.4 configures with nixpkgs' CMake
      # https://github.com/cvc5/cvc5/pull/13015
      (fetchpatch2 {
        name = "cmake-4.5.patch";
        url = "https://github.com/cvc5/cvc5/commit/afabed488b81710676fa81df408989d550779988.diff?full_index=1";
        hash = "sha256-9Od8Ck4NiJYjt49OrgA9SJskLIRFvpbsVcL8G/zTLlo=";
      })
    ];
  });

  wrapperArgs = [
    "--set-default"
    "VERUS_USE_RUSTUP"
    "0"
    "--set-default"
    "VERUSFMT"
    (lib.getExe verusfmt)
    "--set-default"
    "VERUS_CVC5_PATH"
    (lib.getExe cvc5')
  ]
  ++ lib.optionals withSingular [
    "--set-default"
    "VERUS_SINGULAR_PATH"
    (lib.getExe singular)
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "verus";
  version = "0.2026.12.13.c2ee748";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "verus-lang";
    repo = "verus";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-6v+2Jml/TWlztsiJ/C48Zk/vv1MQ0NV85egFOVkuZ0M=";
  };

  sourceRoot = "${finalAttrs.src.name}/source";

  cargoHash = "sha256-7+mH3aJOrYCEJBKBOuPmebLYrzT/DH2UMB224phADD0=";

  patches = [
    # Let rust_verify_test find the Verus build under cargoCheckHook
    # https://github.com/verus-lang/verus/pull/3761
    (fetchpatch2 {
      name = "rust-verify-test-target-dir.patch";
      url = "https://github.com/verus-lang/verus/compare/0cb6361dbf38efb4e8d7eb9485bfbe236838dc00...2863ae32bed382a4f7af3f0e6e4fd73b30359c8c.diff?full_index=1";
      relative = "source";
      hash = "sha256-de67MqbomPpRoMYpXNduIP9TumOm951ERbh+EglUJgU=";
    })
    # Let create-manifest run without git in preBuild
    # https://github.com/verus-lang/verus/pull/3762
    (fetchpatch2 {
      name = "create-manifest-without-git.patch";
      url = "https://github.com/verus-lang/verus/commit/6f6d585029173f1bb90d77ac8fcf1ce2039b2918.patch?full_index=1";
      relative = "source";
      hash = "sha256-nM+mSQmWnsSnB2X9VkYomTmqfeL/YtTPEkCi9xQ2x1U=";
    })
    # Let cargo-verus run under cargo-auditable
    # https://github.com/verus-lang/verus/pull/3765
    (fetchpatch2 {
      name = "rustc-workspace-wrapper.patch";
      url = "https://github.com/verus-lang/verus/commit/a92b1f75161ba7ac4759a019efa1bfa4cb9666fc.patch?full_index=1";
      relative = "source";
      hash = "sha256-OO4sdKC8jrbs5lOffHCLdWGOd+fl++frt90eumAau9c=";
    })
  ];

  postPatch = ''
    # Stop cargoSetupHook's target rustflags from overriding upstream's
    # https://github.com/NixOS/nixpkgs/pull/603979
    substituteInPlace .cargo/config.toml --replace-fail \
      'rustflags = [' \
      "[target.'cfg(all())']
    rustflags = ["

    # Adapt rustc-workspace-wrapper.patch to this release
    substituteInPlace rust_verify/src/main.rs \
      --replace-fail "&& arg != rust_verify::driver::ERASE_DRIVER_ARG" ""
  '';

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    rustc.llvm
    zstd
  ];

  env = {
    VARGO_BUILD_VERSION = finalAttrs.version;
    VARGO_BUILD_SHA = lib.last (lib.splitString "." finalAttrs.version);
    VARGO_TOOLCHAIN = "${rustc.version}-${stdenv.hostPlatform.rust.rustcTarget}";
    VERUS_USE_RUSTUP = "0";
  };

  buildFeatures = lib.optional withSingular "rust_verify/singular";

  cargoBuildFlags = [
    "--package=rust_verify"
    "--package=verus"
    "--package=cargo-verus"
    "--package=cargo-verus-toolchains"
  ];

  # Provide toolchain manifest for cargo-verus
  preBuild = ''
    cargo run -p cargo-verus-toolchains --bin create-manifest -- \
      --write-to-dir cargo-verus/toolchain-manifests
  '';

  # Gather the binaries and vstd in target-verus/release for create-release
  postBuild = ''
    mkdir -p target-verus/release
    cp target-verus/${stdenv.hostPlatform.rust.cargoShortTarget}/release/{rust_verify,verus,cargo-verus,create-release} \
      target-verus/release/
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -add_rpath "${rustc.unwrapped}/lib" target-verus/release/rust_verify
  ''
  + ''
    # Verus' .cargo/config.toml expects the solvers in the source root
    ln -s ${lib.getExe z3'} z3
    ln -s ${lib.getExe cvc5'} cvc5

    target-verus/release/cargo-verus build --release --manifest-path vstd/Cargo.toml
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib
    target-verus/release/create-release --output-dir $out/lib/verus

    for program in verus cargo-verus; do
      makeWrapper $out/lib/verus/$program $out/bin/$program ${lib.escapeShellArgs wrapperArgs}
    done

    runHook postInstall
  '';

  cargoTestFlags = [
    "--package=air"
    "--package=cargo-verus"
    "--package=cargo-verus-toolchains"
    "--package=rust_verify_test"
  ];
  # Override the buildFeatures default since rust_verify isn't tested
  checkFeatures = lib.optional withSingular "rust_verify_test/singular";
  checkFlags = [
    # Require network access to fetch vstd
    "--skip=package_depends_on_vstd_directly_via_git_rev"
    "--skip=package_depends_on_vstd_directly_via_git_tag"
    "--skip=package_depends_on_vstd_directly_via_registry"
  ];
  # The Singular tests run rust_verify directly and miss wrapperArgs
  preCheck = lib.optionalString withSingular ''
    export VERUS_SINGULAR_PATH=${lib.getExe singular}
  '';

  nativeInstallCheckInputs = [
    gitMinimal
    versionCheckHook
  ];
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    # Make sure verus finds vstd and its solvers
    $out/bin/verus ../examples/guide/getting_started.rs
    $out/bin/verus -V cvc5 ../examples/assorted_demo.rs
    ${lib.optionalString withSingular "$out/bin/verus ../examples/integer_ring/integer_ring.rs"}

    # Make sure cargo-verus finds its toolchain manifest and verusfmt
    cd "$NIX_BUILD_TOP"
    $out/bin/cargo-verus verus new --bin check-new
    substituteInPlace check-new/Cargo.toml --replace-fail 'vstd =' '# vstd =' # cargo metadata would fetch vstd
    $out/bin/cargo-verus verus fmt --check --manifest-path check-new/Cargo.toml

    runHook postInstallCheck
  '';

  passthru = {
    cvc5 = cvc5';
    z3 = z3';
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script {
        extraArgs = [ "--version-regex=^release/([0-9a-f.]+)$" ];
      })
      ./update-pins.sh
    ];
  };

  meta = {
    description = "Verified Rust for low-level systems code";
    homepage = "https://github.com/verus-lang/verus";
    changelog = "https://github.com/verus-lang/verus/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ anish ];
    platforms = lib.intersectLists (lib.platforms.linux ++ lib.platforms.darwin) rustc.meta.platforms;
    mainProgram = "verus";
  };
})
