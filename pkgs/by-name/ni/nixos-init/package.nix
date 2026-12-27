{
  lib,
  rustPlatform,
  clippy,
  rustfmt,
  nixosTests,
  inTreeCargoUpdater,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nixos-init";
  version = "0.1.0";

  __structuredAttrs = true;

  src = lib.sourceFilesBySuffices ./. [
    ".rs"
    ".toml"
    ".lock"
  ];

  cargoLock = {
    lockFile = ./Cargo.lock;
  };

  stripAllList = [ "bin" ];

  passthru.updateScript = inTreeCargoUpdater {
    crateDir = ./.;
    packageFile = ./package.nix;
  };

  passthru.tests = {
    lint-format = finalAttrs.finalPackage.overrideAttrs (
      _: previousAttrs: {
        pname = previousAttrs.pname + "-lint-format";
        nativeCheckInputs = (previousAttrs.nativeCheckInputs or [ ]) ++ [
          clippy
          rustfmt
        ];
        checkPhase = ''
          cargo clippy
          cargo fmt --check
        '';
      }
    );
    inherit (nixosTests) activation-nixos-init;
  };

  binaries = [
    "initrd-init"
    "find-etc"
    "clear-etc-opaque"
    "resolve-in-root"
    "env-generator"
  ];

  postInstall = ''
    for binary in "''${binaries[@]}"; do
      ln -s $out/bin/nixos-init $out/bin/$binary
    done
  '';

  meta = {
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nikstur ];
    platforms = lib.platforms.linux;
  };
})
