{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-openlibrary";
  version = "2";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-openlibrary";
    tag = "v${finalAttrs.version}";
    hash = "sha256-s99uicLb5x/bayaMJ17Wcg8Csj9cR1O/Cl/Gsvn1GWo=";
  };

  projectFile = "Jellyfin.Plugin.OpenLibrary/Jellyfin.Plugin.OpenLibrary.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Provides book and author metadata from OpenLibrary";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-openlibrary";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-openlibrary/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
