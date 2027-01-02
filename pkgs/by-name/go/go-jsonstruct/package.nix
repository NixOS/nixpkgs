{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "go-jsonstruct";
  version = "3.4.0";

  src = fetchFromGitHub {
    owner = "twpayne";
    repo = "go-jsonstruct";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vxv+UX4nrzDCqABazqYCSPt7qV1pW3ZEkScX9dibzT8=";
  };

  vendorHash = "sha256-7kwJh0PFrfeXeXx16Sgfq8xsVCjD9GWjQ/7cSNg3SAc=";

  __structuredAttrs = true;

  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Go struct generator from JSON or YAML";
    homepage = "https://github.com/twpayne/go-jsonstruct";
    changelog = "https://github.com/twpayne/go-jsonstruct/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ poptart ];
    mainProgram = "gojsonstruct";
  };
})
