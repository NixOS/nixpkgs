{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-tvmaze";
  version = "14";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-tvmaze";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wPNWYglvphbUWm9EdvAKe+KVPEafMq3g2fq/YHijZMw=";
  };

  projectFile = "Jellyfin.Plugin.TvMaze/Jellyfin.Plugin.TvMaze.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Get TV metadata from TVmaze";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-tvmaze";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-tvmaze/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
