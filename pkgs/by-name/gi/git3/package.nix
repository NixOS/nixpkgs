# While we're waiting for the real Git v3 to be released, this provides access
# to the breaking changes it's expected to introduce.
{ lib, git, ... }@args:
assert lib.assertMsg (lib.versionOlder git.version "3")
  "git3 packaging needs updating to use the real Git v3";
git.override ({ withBreakingChanges = true; } // removeAttrs args [ "git" ])
