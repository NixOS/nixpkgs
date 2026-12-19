{ rustPlatform, src }:

rustPlatform.buildRustPackage {
  pname = "cake-wallet-sp-scanner";
  version = "0.1.0-unstable-2025-09-25";
  inherit src;

  sourceRoot = "${src.name}/rust";

  # Upstream does not ship a lockfile.
  postPatch = ''
    cp ${./sp-scanner-Cargo.lock} Cargo.lock
  '';

  cargoLock = {
    lockFile = ./sp-scanner-Cargo.lock;
    outputHashes."silentpayments-0.1.1" = "sha256-sLbn0D7Muih+qhW2qwel1kV254SoxVvtf4oPmdT8QNw=";
  };
}
