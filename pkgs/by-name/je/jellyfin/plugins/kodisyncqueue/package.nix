{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-kodisyncqueue";
  version = "16";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-kodisyncqueue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-B90taUfnzd7LTY31ivUUMSrgBBV1PsH35ajevKFkzC4=";
  };

  projectFile = "Jellyfin.Plugin.KodiSyncQueue/Jellyfin.Plugin.KodiSyncQueue.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "This plugin will track all media changes while Kodi clients are offline to decrease sync times";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-kodisyncqueue";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-kodisyncqueue/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
