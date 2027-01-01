{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-opensubtitles";
  version = "25";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-opensubtitles";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h345K/HD4iOsN49kDqRNME5/3vDdVtywYLiwnkJdYbA=";
  };

  projectFile = "Jellyfin.Plugin.OpenSubtitles/Jellyfin.Plugin.OpenSubtitles.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Download subtitles from the internet to use with your media files";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-opensubtitles";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-opensubtitles/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
