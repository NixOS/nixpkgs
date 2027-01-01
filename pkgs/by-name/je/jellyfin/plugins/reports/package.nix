{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-reports";
  version = "20";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-reports";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dOhDxXAOoU2Dk/eN9Fsxatj9XDt9YcdPy3bWVpd9jew=";
  };

  projectFile = "Jellyfin.Plugin.Reports/Jellyfin.Plugin.Reports.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Generate reports of your media library";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-reports";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-reports/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
