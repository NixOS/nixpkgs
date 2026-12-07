# Don't use pkgs/top-level/aliases.nix as we do want to be able to pin Git v2
# within Nixpkgs.
{ lib, gitMinimal }:
assert lib.assertMsg (lib.versionOlder gitMinimal.version "3")
  "gitMinimal2 should be pinned to Git v2";
gitMinimal
