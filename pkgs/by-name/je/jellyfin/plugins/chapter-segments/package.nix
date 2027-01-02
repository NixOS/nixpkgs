{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-chapter-segments";
  version = "5";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-chapter-segments";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iux1NTc0tCYzN84dru/xHLJ8zOzWOhNq1AbDMwK4ovw=";
  };

  projectFile = "Jellyfin.Plugin.ChapterSegments/Jellyfin.Plugin.ChapterSegments.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Create media segments based on chapters";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-chapter-segments";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-chapter-segments/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
