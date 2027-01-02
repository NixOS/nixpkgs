{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "podcast-dl";
  version = "12.1.8";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "lightpohl";
    repo = "podcast-dl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/TZuQG25N4v1tudQ7fGEua/uOz5clmbxscNzU5q3zhA=";
  };

  npmDepsHash = "sha256-qqs4mZPU5IufDwBnbD9Vhs7rHTg5ZYdRXHhWzvQBszE=";

  dontNpmBuild = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A CLI for downloading podcasts";
    homepage = "https://github.com/lightpohl/podcast-dl";
    changelog = "https://github.com/lightpohl/podcast-dl/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jecaro ];
    mainProgram = "podcast-dl";
    platforms = lib.platforms.all;
  };
})
