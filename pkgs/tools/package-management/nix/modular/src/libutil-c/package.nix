{
  lib,
  mkMesonLibrary,

  nix-util,

  # Configuration Options

  version,
  withPluginCAPI,
}:

mkMesonLibrary (finalAttrs: {
  pname = "nix-util-c";
  inherit version;

  workDir = ./.;

  propagatedBuildInputs = [
    nix-util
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
