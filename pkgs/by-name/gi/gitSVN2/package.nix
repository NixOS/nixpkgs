# Don't use pkgs/top-level/aliases.nix as we do want to be able to pin Git v2
# within Nixpkgs.
{ lib, gitSVN, ... }@args:
assert lib.assertMsg (lib.versionOlder gitSVN.version "3") "gitSVN2 should be pinned to Git v2";
gitSVN.override (removeAttrs args [ "gitSVN" ])
