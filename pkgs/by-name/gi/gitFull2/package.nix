# Don't use pkgs/top-level/aliases.nix as we do want to be able to pin Git v2
# within Nixpkgs.
{ lib, gitFull, ... }@args:
assert lib.assertMsg (lib.versionOlder gitFull.version "3") "gitFull2 should be pinned to Git v2";
gitFull.override (removeAttrs args [ "gitFull" ])
