{ lib, callPackage, ... }@args:

let
  common = opts: callPackage (import ./builder.nix lib opts);
  extraArgs = removeAttrs args [ "callPackage" ];
in
rec {
  rke2_1_34 = (common (import ./1_34/versions.nix) extraArgs).overrideAttrs {
    meta.knownVulnerabilities = [ "rke2_1_34 has reached end-of-life on 2026-10-27" ];
  };

  rke2_1_35 = common (import ./1_35/versions.nix) extraArgs;

  rke2_1_36 = common (import ./1_36/versions.nix) extraArgs;

  rke2_1_37 = common (import ./1_37/versions.nix) extraArgs;

  # Automatically set by update script, changes shouldn't be backported
  rke2_stable = rke2_1_36;
  rke2_latest = rke2_1_37;
}
