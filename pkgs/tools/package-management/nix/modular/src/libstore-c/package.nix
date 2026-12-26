{
  lib,
  mkMesonLibrary,

  nix-util-c,
  nix-store,

  # Configuration Options

  version,
  withPluginCAPI,
}:

mkMesonLibrary (finalAttrs: {
  pname = "nix-store-c";
  inherit version;

  workDir = ./.;

  propagatedBuildInputs = [
    nix-util-c
    nix-store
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
