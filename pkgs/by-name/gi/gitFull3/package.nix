# While we're waiting for the real Git v3 to be released, this provides access
# to the breaking changes it's expected to introduce.
{ lib, gitFull, ... }@args:
assert lib.assertMsg (lib.versionOlder gitFull.version "3")
  "gitFull3 packaging needs updating to use the real Git v3";
gitFull.override ({ withBreakingChanges = true; } // removeAttrs args [ "gitFull" ])
