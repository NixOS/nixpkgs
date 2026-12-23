{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "kamel";
  version = "2.12.0";

  src = fetchFromGitHub {
    owner = "apache";
    repo = "camel-k";
    tag = "v${finalAttrs.version}";
    hash = "sha256-buv8nRjPfSHSXa4TAaThee6a+l8tSfMJoc3U1N3HcDE=";
  };

  vendorHash = "sha256-MYqTOCKol3hrMJUw6zL0E27y3jVXOzh5pztkr+vWDPc=";

  subPackages = [ "cmd/kamel" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-X github.com/apache/camel-k/v2/pkg/util/defaults.GitCommit=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line client for Apache Camel K";
    homepage = "https://camel.apache.org/camel-k/";
    changelog = "https://github.com/apache/camel-k/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "kamel";
    maintainers = [ lib.maintainers.knockknock10 ];
  };
})
