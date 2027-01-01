{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-tmdbboxsets";
  version = "15";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-tmdbboxsets";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K7dMuAK5y5TyLSPfFhiafWmy7mpX2CPMmOlkAdc4UlY=";
  };

  projectFile = "Jellyfin.Plugin.TMDbBoxSets/Jellyfin.Plugin.TMDbBoxSets.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Automatically create movie box sets based on TMDb collections";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-tmdbboxsets";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-tmdbboxsets/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
