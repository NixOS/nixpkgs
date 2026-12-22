{
  lib,
  callPackage,
}:
lib.packagesFromDirectoryRecursive {
  # Add the obs team to every plugin in the set, and a test that OBS loads it,
  # with the OBS it is built for
  callPackage =
    path: args:
    let
      testPlugin = callPackage ./test-plugin.nix (
        lib.optionalAttrs (args ? obs-studio) { inherit (args) obs-studio; }
      );
    in
    (callPackage path args).overrideAttrs (
      finalAttrs: prevAttrs: {
        meta = prevAttrs.meta // {
          teams = (prevAttrs.meta.teams or [ ]) ++ [ lib.teams.obs ];
        };
        passthru = prevAttrs.passthru or { } // {
          tests = prevAttrs.passthru.tests or { } // {
            obs-studio = testPlugin finalAttrs.finalPackage;
          };
        };
      }
    );
  directory = ./plugins;
}
