{
  aws-lc,
  lib,
  openssl,
  pkg-config,
  protobuf,
  rustPlatform,
  src,
  sqlcipher,
  udev,
  zstd,
}:

rustPlatform.buildRustPackage {
  pname = "cake-wallet-rlz";
  version = "0.1.0-unstable-2026-12-10";
  inherit src;

  cargoHash = "sha256-hTrtFLj9KEFhv53e1dHAysNQgjq0zoJDX5Ewy4oA6W4=";

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlcipher
    udev
    zstd
  ];

  cargoBuildFlags = [ "--lib" ];
  # The integration tests require network access
  doCheck = false;

  postInstall = ''
    rm "$out/lib/librlz.a"
  '';

  meta = {
    description = "Zcash wallet library used by Cake Wallet";
    homepage = "https://github.com/cake-tech/zkool2";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
