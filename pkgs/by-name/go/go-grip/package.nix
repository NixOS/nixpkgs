{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:
buildGoModule (finalAttrs: {
  pname = "go-grip";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "chrishrb";
    repo = "go-grip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h9ai0KIRu01o/b8G9jbnhWi18Dj9s1eTIZez8Drh6aA=";
  };

  vendorHash = "sha256-jIc4OjBIpJJQ32zhStQVoB0N5estTSLO8cpg3ebV0zI=";

  meta = {
    description = "Preview Markdown files locally before committing them";
    homepage = "https://github.com/chrishrb/go-grip";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ heisfer ];
    mainProgram = "go-grip";
  };
})
