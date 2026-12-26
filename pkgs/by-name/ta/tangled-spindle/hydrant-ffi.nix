{
  lib,
  rustPlatform,
  fetchFromTangled,
  cmake,
  pkg-config,
  aws-lc,
  zstd,
  rust-jemalloc-sys,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hydrant-ffi";
  version = "0-unstable-2026-10-21";
  __structuredAttrs = true;

  # Must match the version of tangled.org/ptr.pet/hydrant pinned in tangled-spindle's go.mod,
  # since the Go bindings and this library share a C API
  src = fetchFromTangled {
    did = "did:plc:6v3ul2ptnqctyxwkz5ti4amn";
    rev = "0128352f6b73d26e7ffaa5a79446ef556e452617";
    hash = "sha256-fm0cuIyHjJTSvleJyLbT4E5KugtanuysL/oMOnGhN3I=";
  };

  # Upstream's development config links with clang and wild, neither of which is needed
  postPatch = ''
    rm .cargo/config.toml
  '';

  cargoHash = "sha256-2x8ALFLTx6QRYyJNPfRjf45N2ww4zpkwfe6jXBRfvHk=";

  cargoBuildFlags = [
    "--package"
    "hydrant-ffi"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [ rust-jemalloc-sys ];

  # The static library leaves these to the final link
  propagatedBuildInputs = [
    aws-lc
    zstd
  ];

  postInstall = ''
    install -Dm644 ffi/include/hydrant.h -t $out/include
  '';

  meta = {
    description = "C bindings for hydrant, an AT Protocol indexer";
    homepage = "https://tangled.org/ptr.pet/hydrant";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ esteve ];
    platforms = lib.platforms.unix;
  };
})
