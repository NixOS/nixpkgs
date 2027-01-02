{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-subtitleextract";
  version = "8";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-subtitleextract";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Q7FISCWo0aR2w453UDoBwi4MN1XG/zP7/iCn2rf2Yk0=";
  };

  projectFile = "Jellyfin.Plugin.SubtitleExtract/Jellyfin.Plugin.SubtitleExtract.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Extracts embedded subtitles proactively";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-subtitleextract";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-subtitleextract/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
