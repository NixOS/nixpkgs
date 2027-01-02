{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-coverartarchive";
  version = "10";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-coverartarchive";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o0QNnsMcntvrhbATYaAXfhdTNPUMOQnq3oMIie3Ktb4=";
  };

  projectFile = "Jellyfin.Plugin.CoverArtArchive/Jellyfin.Plugin.CoverArtArchive.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Provides album artwork from the MusicBrainz Cover Art Archive";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-coverartarchive";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-coverartarchive/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
