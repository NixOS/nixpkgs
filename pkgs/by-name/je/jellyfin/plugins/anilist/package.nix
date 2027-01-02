{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-anilist";
  version = "15";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-anilist";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2O8hMLU4hNU7PbryBMF+0eOtNDIGuB3D9Njn4FPHz0s=";
  };

  postPatch = ''
    substituteInPlace ${finalAttrs.projectFile} --replace-fail "10.0.11" "10.0.14"
  '';

  projectFile = "Jellyfin.Plugin.AniList/Jellyfin.Plugin.AniList.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "AniList metadata provider";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-anilist";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-anilist/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
