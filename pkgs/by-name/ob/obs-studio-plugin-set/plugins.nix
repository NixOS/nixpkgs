{
  lib,
  callPackage,
}:
lib.packagesFromDirectoryRecursive {
  # Add the obs team to every plugin in the set
  callPackage =
    path: args:
    (callPackage path args).overrideAttrs (prevAttrs: {
      meta = prevAttrs.meta // {
        teams = (prevAttrs.meta.teams or [ ]) ++ [ lib.teams.obs ];
      };
    });
  directory = ./plugins;
}
