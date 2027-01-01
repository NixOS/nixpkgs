{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-discogs";
  version = "3";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-discogs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HfmIoMENTJ7M+7akpZC4D6QI7EdEds4d5nklDQ24wwI=";
  };

  projectFile = "Jellyfin.Plugin.Discogs/Jellyfin.Plugin.Discogs.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Get music metadata from Discogs";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-discogs";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-discogs/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
