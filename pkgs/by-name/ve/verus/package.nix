{
  lib,
  stdenv,
  rustPackages_1_100,
  _experimental-update-script-combinators,
  fetchFromGitHub,
  makeBinaryWrapper,
  pkg-config,
  nix-update-script,
  singular,
  verusfmt,
  z3,
  zstd,
  withSingular ? false,
}:

let
  inherit (rustPackages_1_100) cargo rustPlatform rustc;

  z3' = z3.overrideAttrs (prevAttrs: {
    version = "4.16.0";
    src = prevAttrs.src.override { hash = "sha256-DnhX3kxggnFmyYwXEPBsBA1rh4oor1oIJR5TMJk/jvc="; };
  });

  wrapperArgs = [
    "--set-default"
    "VERUS_USE_RUSTUP"
    "0"
    "--set-default"
    "VERUSFMT"
    (lib.getExe verusfmt)
  ]
  ++ lib.optionals withSingular [
    "--set-default"
    "VERUS_SINGULAR_PATH"
    (lib.getExe singular)
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "verus";
  version = "0.2026.12.06.d8ac11a";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "verus-lang";
    repo = "verus";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-KvSqjuHyJM7yp8w4RBsT+ipRZw7Si0hQ+Hm9/T4Tv6g=";
  };

  sourceRoot = "${finalAttrs.src.name}/source";

  cargoHash = "sha256-KFVsdrD7stx+m49XUmfY8Plfd0Tc+lll+LxyIzZJ5oI=";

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

  postBuild = ''
    mkdir -p target-verus/release
    cp target-verus/${stdenv.hostPlatform.rust.cargoShortTarget}/release/{rust_verify,verus,cargo-verus,create-release} \
      target-verus/release/
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -add_rpath "${rustc.unwrapped}/lib" target-verus/release/rust_verify
  ''
  + ''
    ln -s ${lib.getExe z3'} z3
    CARGO=${lib.getExe cargo} target-verus/release/cargo-verus build --release --offline \
      --manifest-path vstd/Cargo.toml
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

  doCheck = false;

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/verus ../examples/guide/getting_started.rs
    ${lib.optionalString withSingular "$out/bin/verus ../examples/integer_ring/integer_ring.rs"}

    runHook postInstallCheck
  '';

  passthru = {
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
