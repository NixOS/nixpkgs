{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-webhook";
  version = "22";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-webhook";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FpRfqEJVDLRh+lklC5lMk5bTEGAREU38zfEbWC2oOZA=";
  };

  projectFile = "Jellyfin.Plugin.Webhook/Jellyfin.Plugin.Webhook.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Sends notifications to destinations via webhooks.";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-webhook";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-webhook/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
