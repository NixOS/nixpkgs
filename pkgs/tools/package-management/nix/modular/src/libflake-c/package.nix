{
  lib,
  mkMesonLibrary,

  nix-store-c,
  nix-expr-c,
  nix-fetchers-c,
  nix-flake,

  # Configuration Options

  version,
  withPluginCAPI,
}:

mkMesonLibrary (finalAttrs: {
  pname = "nix-flake-c";
  inherit version;

  workDir = ./.;

  propagatedBuildInputs = [
    nix-expr-c
    nix-store-c
    nix-fetchers-c
    nix-flake
  ];

  mesonFlags =
    if lib.versionAtLeast version "2.37pre20261220" then
      lib.optional withPluginCAPI "-Ddefault_library=both"
    else
      lib.optional (lib.versionAtLeast (lib.versions.majorMinor version) "2.35") (
        lib.mesonBool "plugin-c-api" withPluginCAPI
      );

  meta = {
    platforms = lib.platforms.unix ++ lib.platforms.windows;
  };

})
