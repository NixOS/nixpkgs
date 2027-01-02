{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-kitsu";
  version = "8";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-kitsu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SgA/xTwWRMnXLXoe4a+nBH98mqQB7WBbSa0Bb1VGm3w=";
  };

  projectFile = "Jellyfin.Plugin.Kitsu/Jellyfin.Plugin.Kitsu.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Kitsu metadata provider";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-kitsu";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-kitsu/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
