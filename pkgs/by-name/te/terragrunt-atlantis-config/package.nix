{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "terragrunt-atlantis-config";
  version = "1.26.5";

  src = fetchFromGitHub {
    owner = "dbccompany";
    repo = "terragrunt-atlantis-config";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/VsFs0u38xKrV6SEpINnUwInvQycyVmKn58kbSGhobA=";
  };

  vendorHash = "sha256-K+K0PhgD+TnyNt0LkTu8DhbFlsDwb6QDzq+GU6u3bhw=";

  env.CGO_ENABLED = 0;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  doCheck = false; # requires network access

  ldflags = [
    "-X main.VERSION=${finalAttrs.version}"
  ];

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/dbccompany/terragrunt-atlantis-config";
    changelog = "https://github.com/dbccompany/terragrunt-atlantis-config/releases/tag/v${finalAttrs.version}";
    description = "Generate Atlantis Config for Terragrunt projects";
    mainProgram = "terragrunt-atlantis-config";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      yethal
    ];
  };
})
