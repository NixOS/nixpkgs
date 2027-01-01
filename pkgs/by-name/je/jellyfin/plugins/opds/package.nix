{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-opds";
  version = "8";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-opds";
    tag = "v${finalAttrs.version}";
    hash = "sha256-clIJEuQNKDbXneKQ+uz0H22zT/JiPYvTZNQc6GDxsec=";
  };

  projectFile = "Jellyfin.Plugin.Opds/Jellyfin.Plugin.Opds.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Provides an OPDS feed for book browsing";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-opds";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-opds/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
