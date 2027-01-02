{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-dlna";
  version = "14";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-dlna";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BooZ4ait/PXub5+CeEdkyytGwVgTF2GSzZNkAbcj4vM=";
  };

  projectFile = "src/Jellyfin.Plugin.Dlna/Jellyfin.Plugin.Dlna.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Adds DLNA capability to Jellyfin";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-dlna";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-dlna/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
