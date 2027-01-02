{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-folio";
  version = "1";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-folio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LpqsdzYEe7H0BvnLyjhYAWleh0XsJZx9Ay2IUaDiLDQ=";
  };

  projectFile = "Jellyfin.Plugin.Folio/Jellyfin.Plugin.Folio.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Organizes book series into collections";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-folio";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-folio/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
