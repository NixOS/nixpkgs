{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-intros";
  version = "5";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-intros";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dHSanzalf5/hivWpFl45fGlcg6YHCeEZ3Cqc3K0ENk8=";
  };

  projectFile = "Jellyfin.Plugin.LocalIntros/Jellyfin.Plugin.LocalIntros.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Plays randomly selected pre-roll videos from local storage";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-intros";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-intros/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
