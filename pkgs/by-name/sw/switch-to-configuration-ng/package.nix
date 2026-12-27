{
  buildPackages,
  clippy,
  dbus,
  inTreeCargoUpdater,
  lib,
  nixosTests,
  pkg-config,
  rustPlatform,
}:

rustPlatform.buildRustPackage {
  pname = "switch-to-configuration";
  version = "0.1.0";

  src = builtins.filterSource (name: _: !(lib.hasSuffix ".nix" name)) ./.;

  cargoLock.lockFile = ./Cargo.lock;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ dbus ];

  env.SYSTEMD_DBUS_INTERFACE_DIR = "${buildPackages.systemd}/share/dbus-1/interfaces";

  nativeCheckInputs = [
    clippy
  ];

  preCheck = ''
    echo "Running clippy..."
    cargo clippy -- -Dwarnings
  '';

  passthru.updateScript = inTreeCargoUpdater {
    crateDir = ./.;
    packageFile = ./package.nix;
  };

  passthru.tests = {
    inherit (nixosTests)
      switchTest
      switchTest-basics
      switchTest-units
      switchTest-user
      activation-template-dropin
      ;
  };

  meta = {
    description = "NixOS switch-to-configuration program";
    mainProgram = "switch-to-configuration";
    maintainers = with lib.maintainers; [ jmbaur ];
    license = lib.licenses.mit;
  };
}
