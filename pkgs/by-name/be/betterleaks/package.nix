{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "betterleaks";
  version = "2.0.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "betterleaks";
    repo = "betterleaks";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/GzrbuIToZHrLpIkDuvYxSyk0QBS5rYs0PGFGrKrIxo=";
  };

  vendorHash = "sha256-lpno7O9u27gSlCNjkEmPTXsqDKI8Q0/XdFmI0JAk/Ss=";

  ldflags = [
    "-s"
    "-X=github.com/betterleaks/betterleaks/v2/version.Version=${finalAttrs.version}"
  ];

  subPackages = [
    "."
  ];

  env.CGO_ENABLED = 0;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/betterleaks";
  versionCheckProgramArg = "version";

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--use-github-releases" ];
  };

  meta = {
    description = "Scan code for secrets";
    homepage = "https://github.com/betterleaks/betterleaks";
    changelog = "https://github.com/betterleaks/betterleaks/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      kachick
      sshine
    ];
    mainProgram = "betterleaks";
  };
})
