{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-trakt";
  version = "33";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-trakt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ow6WQlQGweOyXrzo3YHk3wFNAQAR+wrN5kQ+ElAHAqQ=";
  };

  projectFile = "Trakt/Trakt.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Record your watched media with Trakt";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-trakt";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-trakt/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
