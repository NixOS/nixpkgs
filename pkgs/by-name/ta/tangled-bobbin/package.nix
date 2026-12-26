{
  lib,
  rustPlatform,
  tangled-knot,
  pkg-config,
  protobuf,
  aws-lc,
  zstd,
  rust-jemalloc-sys-unprefixed,
  cacert,
  gitMinimal,
  writableTmpDirAsHomeHook,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tangled-bobbin";
  # Upstream does not version or tag bobbin (its crates use the 0.0.1 workspace placeholder),
  # so build it from the same snapshot of the shared workspace as the knot
  inherit (tangled-knot) version src cargoDeps;
  __structuredAttrs = true;

  cargoBuildFlags = [
    "--package"
    "bobbin"
  ];

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    zstd
    # bobbin enables tikv-jemallocator's unprefixed_malloc_on_supported_platforms
    rust-jemalloc-sys-unprefixed
  ];

  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeCheckInputs = [
    cacert
    gitMinimal
    writableTmpDirAsHomeHook
  ];

  # Tests start servers on localhost
  __darwinAllowLocalNetworking = true;

  passthru.tests.nixos = nixosTests.tangled-bobbin;

  meta = {
    description = "Index of the Tangled network, serving the Tangled API";
    homepage = "https://tangled.org/tangled.org/core";
    changelog = "https://tangled.org/tangled.org/core/tags/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ esteve ];
    mainProgram = "bobbin";
    platforms = lib.platforms.unix;
  };
})
