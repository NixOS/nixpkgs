{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-googlebooks";
  version = "3";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-googlebooks";
    tag = "v${finalAttrs.version}";
    hash = "sha256-U+9neq4gQuFnX+syOOOkmcq/edi8Ck2axcrATbUydDE=";
  };

  projectFile = "Jellyfin.Plugin.GoogleBooks/Jellyfin.Plugin.GoogleBooks.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Pulls book metadata and cover images from Google Books.";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-googlebooks";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-googlebooks/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
