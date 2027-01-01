{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-anidb";
  version = "13";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-anidb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OeSaRqY8d+ChUHknpQXhvFmEb7z9NcrekrYJ9FERS8w=";
  };

  projectFile = "Jellyfin.Plugin.AniDB/Jellyfin.Plugin.AniDB.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "AniDB metadata provider";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-anidb";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-anidb/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
