{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-transcodekiller";
  version = "5";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-transcodekiller";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gr8I2KSYzNAmI3wmYKlqnzQlYF526oeW/Rg+3tLf5Js=";
  };

  projectFile = "Jellyfin.Plugin.TranscodeKiller/Jellyfin.Plugin.TranscodeKiller.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Kills transcodes above set resolutions to prevent server overload";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-transcodekiller";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-transcodekiller/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
