{
  lib,
  fetchFromGitHub,
  nix-update-script,
  buildNpmPackage,
  versionCheckHook,
  jdk,
}:

buildNpmPackage (finalAttrs: {
  pname = "npm-groovy-lint";
  version = "19.0.2";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "nvuillam";
    repo = "npm-groovy-lint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AurNjLM/eG9s7UHxHWBnzDzuebfiCWwNHLxa4//j56I=";
  };

  npmDepsHash = "sha256-/diJDOD7aDZ3UP4leDTY51cdBlKZ83BZBMhRfn42rtQ=";

  passthru.updateScript = nix-update-script { };

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ jdk ])
  ];

  meta = {
    description = "Lint, format and auto-fix your Groovy / Jenkinsfile / Gradle files using command line";
    homepage = "https://github.com/nvuillam/npm-groovy-lint";
    changelog = "https://github.com/nvuillam/npm-groovy-lint/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jlesquembre ];
    mainProgram = "npm-groovy-lint";
    platforms = lib.platforms.all;
  };
})
