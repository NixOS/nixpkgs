# While we're waiting for the real Git v3 to be released, this provides access
# to the breaking changes it's expected to introduce.
{ lib, gitMinimal, ... }@args:
assert lib.assertMsg (lib.versionOlder gitMinimal.version "3")
  "gitMinimal3 packaging needs updating to use the real Git v3";
gitMinimal.override ({ withBreakingChanges = true; } // removeAttrs args [ "gitMinimal" ])
