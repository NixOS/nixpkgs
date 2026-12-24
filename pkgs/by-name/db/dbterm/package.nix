{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "dbterm";
  version = "0.15.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "shreyam1008";
    repo = "dbterm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-odVyHMcRqJNinXQ0UQK/lFQD3lXNXOpx/DqAFfisLP4=";
  };

  vendorHash = "sha256-w/MhLA/X04aCfSasi1xu43IKZ4JBUVoFXlkCUbV1YpY=";

  subPackages = [ "cmd/dbterm" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Keyboard-first terminal database explorer and SQL client";
    homepage = "https://github.com/shreyam1008/dbterm";
    changelog = "https://github.com/shreyam1008/dbterm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ pinarruiz ];
    mainProgram = "dbterm";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
