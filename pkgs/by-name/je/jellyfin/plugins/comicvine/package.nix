{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-comicvine";
  version = "2";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-comicvine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1TZ08ngB/kOmW6l2anzSwxBuAeBFG+La+KEgV1h4JzA=";
  };

  projectFile = "Jellyfin.Plugin.ComicVine/Jellyfin.Plugin.ComicVine.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Pulls comic metadata and cover images from Comic Vine";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-comicvine";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-comicvine/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
