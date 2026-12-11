{
  lib,
  runTest,
}:
let
  tests = {
    additionalFiles = ./additional-files.nix;
    bios = ./bios.nix;
    checksum = ./checksum.nix;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    devicetree = ./devicetree.nix;
    initrdSecrets = ./initrd-secrets.nix;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    devicetree = ./devicetree.nix;
    initrdSecrets = ./initrd-secrets.nix;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    secureBoot = ./secure-boot.nix;
    specialisations = ./specialisations.nix;
    stableEntry = ./stable-entry.nix;
    uefi = ./uefi.nix;
    distroName = ./distroName.nix;
  };
in
lib.mapAttrs (_: runTest) tests
// {
  # The same tests, installed with limine-install-ng.
  ng = lib.mapAttrs (
    name: test:
    runTest {
      imports = [ test ];
      name = lib.mkForce "${name}-ng";
      defaults.boot.loader.limine.enableNg = true;
    }
  ) tests;
}
