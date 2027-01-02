{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-simkl";
  version = "10";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-simkl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-agjVFU1C9IFy1GG+8DnEIALROkFt2tgLo2+nL7IJDG4=";
  };

  projectFile = "Jellyfin.Plugin.Simkl/Jellyfin.Plugin.Simkl.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Scrobbles watched movies, TV shows, and anime to Simkl";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-simkl";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-simkl/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
