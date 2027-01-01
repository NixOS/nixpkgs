{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-imvdb";
  version = "7";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-imvdb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Uqcg/F82LLdRWMpbx6EgOEQrGKrxjidCwC6SvMMnJHk=";
  };

  projectFile = "Jellyfin.Plugin.IMVDb/Jellyfin.Plugin.IMVDb.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Get Music Video metadata from IMVDb";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-imvdb";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-imvdb/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
