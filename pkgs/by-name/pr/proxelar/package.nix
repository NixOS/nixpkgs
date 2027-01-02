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
  version = "0.9.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "emanuele-em";
    repo = "proxelar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3Ai+gZ74y+/8A9K5Tnl5clNUUPMRVQYCzsFweRhpfu4=";
  };

  cargoHash = "sha256-ccrQGv31gXyVQXZN4rjmYN7iriM84ZMeXmo8Tbr0EZU=";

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
