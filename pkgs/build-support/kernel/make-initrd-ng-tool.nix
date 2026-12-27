{
  rustPlatform,
  lib,
  inTreeCargoUpdater,
}:

rustPlatform.buildRustPackage {
  pname = "make-initrd-ng";
  version = "0.1.0";

  src = ./make-initrd-ng;
  cargoLock.lockFile = ./make-initrd-ng/Cargo.lock;

  passthru.updateScript = inTreeCargoUpdater {
    crateDir = ./make-initrd-ng;
    packageFile = ./make-initrd-ng-tool.nix;
  };

  meta = {
    description = "Tool for copying binaries and their dependencies";
    mainProgram = "make-initrd-ng";
    maintainers = with lib.maintainers; [
      elvishjerricco
      k900
    ];
    license = lib.licenses.mit;
  };
}
