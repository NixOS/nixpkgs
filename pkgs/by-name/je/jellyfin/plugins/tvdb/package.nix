{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-tvdb";
  version = "24";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-tvdb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/n+f/6ZuNwHquWGwVqwLYi7TIhg1dBUhKUwcN90Btcg=";
  };

  projectFile = "Jellyfin.Plugin.Tvdb/Jellyfin.Plugin.Tvdb.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Get TV metadata from TheTvdb";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-tvdb";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-tvdb/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
