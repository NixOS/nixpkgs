{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-anisearch";
  version = "0-unstable-2026-09-08";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-anisearch";
    # Revision pinned by jellyfin-meta-plugins to avoid a Nix evaluation warning.
    rev = "ed36483a00d17fd4ba1d09bc427ece4d0c17395a";
    hash = "sha256-koYPZ30M1KVXqhhNYwktzklp1bjSL4zdyC06Y/BDrEw=";
  };

  projectFile = "Jellyfin.Plugin.AniSearch/Jellyfin.Plugin.AniSearch.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "AniSearch metadata provider";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-anisearch";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-anisearch/commit/${finalAttrs.src.rev}";
    license = lib.licenses.gpl2Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
