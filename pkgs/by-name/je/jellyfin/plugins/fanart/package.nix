{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-fanart";
  version = "15";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-fanart";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i0whRANN3ntE/wXWiYdZxdUAxqeYcIrVxXdMlVnlLuI=";
  };

  projectFile = "Jellyfin.Plugin.Fanart/Jellyfin.Plugin.Fanart.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Scrape poster images for movies, shows, and artists in your library";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-fanart";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-fanart/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
