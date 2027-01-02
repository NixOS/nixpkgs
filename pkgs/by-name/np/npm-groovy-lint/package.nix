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
  version = "19.0.3";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "nvuillam";
    repo = "npm-groovy-lint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-m3r70wJSfiiQWuVgtK2L9XfvdouyRQc6KfUXHEt6nk0=";
  };

  npmDepsHash = "sha256-owvgkOMWlTGq0986xE2dsWB3vfomfAzc0Rk7dBTntBc=";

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
