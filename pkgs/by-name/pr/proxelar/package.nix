{
  lib,
  aws-lc,
  clang,
  cmake,
  fetchFromGitHub,
  gitMinimal,
  openssl,
  pkg-config,
  rustPlatform,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "proxelar";
  version = "0.8.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "emanuele-em";
    repo = "proxelar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DDJKHYAUY1cpgPuHLbdrcR9iuln1Ph3a6jLuzXn0jSM=";
  };

  cargoHash = "sha256-FbUCJd1M4BhQszcjuQZK5Xew9R2q55jJXvFosTOMv9o=";

  nativeBuildInputs = [
    clang
    cmake
    gitMinimal
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    openssl
    zstd
  ];

  env = {
    OPENSSL_NO_VENDOR = true;
  };

  meta = {
    description = "Programmable MITM proxy that intercepts HTTP/HTTPS traffic";
    homepage = "https://github.com/emanuele-em/proxelar";
    changelog = "https://github.com/emanuele-em/proxelar/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "proxelar";
  };
})
