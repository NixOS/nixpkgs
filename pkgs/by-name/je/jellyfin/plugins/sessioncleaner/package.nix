{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-sessioncleaner";
  version = "6";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-sessioncleaner";
    tag = "v${finalAttrs.version}";
    hash = "sha256-izZt7TcF05hwCaGlzahTbSQDochORqgt+klrOd2tXhc=";
  };

  projectFile = "Jellyfin.Plugin.SessionCleaner/Jellyfin.Plugin.SessionCleaner.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Removes old sessions (devices)";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-sessioncleaner";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-sessioncleaner/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
