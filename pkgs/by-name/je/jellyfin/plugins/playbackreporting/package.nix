{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-playbackreporting";
  version = "19";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-playbackreporting";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4i2JIzRbzUeIqTtlfUC9nyEF8kZp/7GWmNsSREfExNs=";
  };

  projectFile = "Jellyfin.Plugin.PlaybackReporting/Jellyfin.Plugin.PlaybackReporting.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Collect and show user play statistics";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-playbackreporting";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-playbackreporting/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
