{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "markdown2html-converter";
  version = "2.1.1";

  src = fetchFromGitHub {
    owner = "magiclen";
    repo = "markdown2html-converter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZreAI4MsOPep1qu2rBw9LoYOPbVD2pRhLDExEL6zyPY=";
  };

  cargoHash = "sha256-A37FKJCBVmABeDZCOSL1Ra9WD1sZdedSbdt5KVLo/OM=";

  meta = {
    changelog = "https://github.com/magiclen/markdown2html-converter/releases/tag/v${finalAttrs.version}";
    description = "Tool for converting a Markdown file to a single HTML file with built-in CSS and JS";
    homepage = "https://github.com/magiclen/markdown2html-converter";
    license = lib.licenses.mit;
    mainProgram = "markdown2html-converter";
    maintainers = with lib.maintainers; [ tomasajt ];
  };
})
