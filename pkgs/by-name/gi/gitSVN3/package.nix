# While we're waiting for the real Git v3 to be released, this provides access
# to the breaking changes it's expected to introduce.
{ lib, gitSVN, ... }@args:
assert lib.assertMsg (lib.versionOlder gitSVN.version "3")
  "gitSVN3 packaging needs updating to use the real Git v3";
gitSVN.override ({ withBreakingChanges = true; } // removeAttrs args [ "gitSVN" ])
