# Don't use pkgs/top-level/aliases.nix as we do want to be able to pin Git v2
# within Nixpkgs.
{ lib, git, ... }@args:
assert lib.assertMsg (lib.versionOlder git.version "3") "git2 should be pinned to git v2";
git.override (removeAttrs args [ "git" ])
