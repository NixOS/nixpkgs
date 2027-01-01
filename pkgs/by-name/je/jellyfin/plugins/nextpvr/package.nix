{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-nextpvr";
  version = "15";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-nextpvr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QkPjy/j0VRL3BWc+MnSPifR/T1GiS4AvAuCT4FpBAtA=";
  };

  projectFile = "Jellyfin.Plugin.NextPVR/Jellyfin.Plugin.NextPVR.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Provides access to live TV, program guide, and recordings from NextPVR";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-nextpvr";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-nextpvr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
