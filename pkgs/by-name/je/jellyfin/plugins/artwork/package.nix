{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-artwork";
  version = "3";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-artwork";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0fz6YT3F434NcaL3f6JSWZ7XrAvchFDVXELrJi47VKI=";
  };

  projectFile = "Jellyfin.Plugin.Artwork/Jellyfin.Plugin.Artwork.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Downloads artwork for various media types";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-artwork";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-artwork/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
