{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-tvheadend";
  version = "15";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-tvheadend";
    tag = "v${finalAttrs.version}";
    hash = "sha256-drUSsuQo9QOi8/oN2jVl2Rf3jhT7EOBPAzKNhbOlBqs=";
  };

  projectFile = "TVHeadEnd/TVHeadEnd.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Manage TVHeadend from Jellyfin";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-tvheadend";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-tvheadend/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
