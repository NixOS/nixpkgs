{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "crlite";
  version = "1.0.45-unstable-2026-11-30";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "crlite";
    # tag = "v${finalAttrs.version}";
    rev = "eb3b488875466f47d57dce10bc7a5fe1cce297e3";
    hash = "sha256-HwwKvFv9pTgfVup9HhIRumyUA9s7F632CpkN4cD+H/E=";
  };

  cargoHash = "sha256-6mKc2WzfOPpM78p2nwBYPHLkDXXaiDUNyu6s6rWestc=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/rust-create-cascade --help > /dev/null
    $out/bin/rust-query-crlite   --help > /dev/null
    $out/bin/transcode-clubcard  --help > /dev/null

    runHook postInstallCheck
  '';

  meta = {
    description = "Tools for building and querying CRLite certificate revocation filters";
    homepage = "https://github.com/mozilla/crlite";
    changelog = "https://github.com/mozilla/crlite/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mpl20;
    maintainers = [
      lib.maintainers.skyesoss
      lib.maintainers.cpu
    ];
  };
})
