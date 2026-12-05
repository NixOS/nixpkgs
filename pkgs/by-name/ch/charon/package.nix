{
  lib,
  fetchFromGitHub,
  stdenv,
  rust-bin,
  makeRustPlatform,

  # nativeBuildInputs
  makeWrapper,
  cctools,
}:
let
  rustToolchain = rust-bin.fromRustupToolchainFile ./rust-toolchain;

  rustPlatform = makeRustPlatform {
    cargo = rustToolchain;
    rustc = rustToolchain;
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "charon";
  version = "2026.08.15";

  src = fetchFromGitHub {
    owner = "AeneasVerif";
    repo = "charon";
    tag = "nightly-${finalAttrs.version}";
    hash = "sha256-ecRxops1EdgTulggQDA2yCFxjMp1LNnF5EEWTIsyIZw=";
  };

  # The `cargo.toml` file is not at the src root.
  # Rather its under `charon/`
  cargoRoot = "charon";
  buildAndTestSubdir = "charon";

  cargoHash = lib.fakeHash;

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
  ];

  doCheck = false;

  # Charon requires the rust toolchain at runtime for the semantic parsing stuff
  postFixup = ''
    wrapProgram $out/bin/charon \
    --set CHARON_TOOLCHAIN_IS_IN_PATH 1 \
    --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ rustToolchain ]}" \
    --prefix PATH : "${lib.makeBinPath [ rustToolchain ]}"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -add_rpath \
    "${rustToolchain}/lib" \
    "$out/bin/charon-driver"
  '';

  meta = {
    description = "Analyze Rust crates without touching compiler internals";
    homepage = "https://github.com/AeneasVerif/charon";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      GaetanLepage
      evanwporter
    ];
    platforms = lib.platforms.all;
    mainProgram = "charon";
  };
})
