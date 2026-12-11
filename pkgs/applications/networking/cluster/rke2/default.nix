{ lib, callPackage, ... }@args:

let
  common = opts: callPackage (import ./builder.nix lib opts);
  extraArgs = removeAttrs args [ "callPackage" ];
in
rec {
<<<<<<< HEAD
<<<<<<< HEAD
  rke2_1_34 = common (import ./1_34/versions.nix) extraArgs;

=======
<<<<<<< HEAD
  rke2_1_34 = common (import ./1_34/versions.nix) extraArgs;

=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  rke2_1_34 = common (import ./1_34/versions.nix) extraArgs;

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  rke2_1_35 = common (import ./1_35/versions.nix) extraArgs;

  rke2_1_36 = common (import ./1_36/versions.nix) extraArgs;

  rke2_1_37 = common (import ./1_37/versions.nix) extraArgs;

  # Automatically set by update script, changes shouldn't be backported
  rke2_stable = rke2_1_36;
  rke2_latest = rke2_1_37;
}
