{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-lrclib";
  version = "5";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-lrclib";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HPlilULz96s/LeIyh9TE9oHqXIejBTNO2uxXWNkFJZk=";
  };

  projectFile = "Jellyfin.Plugin.LrcLib/Jellyfin.Plugin.LrcLib.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Download lyrics from https://lrclib.net/";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-lrclib";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-lrclib/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
