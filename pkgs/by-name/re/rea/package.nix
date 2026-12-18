{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
  nodejs,
  versionCheckHook,
}:

buildNpmPackage (finalAttrs: {
  pname = "rea";
  version = "7.2.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "morluto";
    repo = "rea";
    tag = "rea-agents-${finalAttrs.version}";
    hash = "sha256-nwvTyF9j/Hpo4H+F8xwiWxJoEsqwXTzWeMs17fr4VmU=";
  };

  inherit nodejs;
  npmDepsHash = "sha256-XxeR0aO5B4ADtqOnBKIIGjxDKYliR6fbGDpkKAUGqTs=";

  npmFlags = [ "--ignore-scripts" ];

  npmBuildScript = "compile";

  postBuild = ''
    npm run artifacts:skills
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^rea-agents-([0-9]+\\.[0-9]+\\.[0-9]+)$"
    ];
  };

  meta = {
    description = "Reverse engineer anything from the terminal or agent with one CLI and MCP server";
    homepage = "https://github.com/morluto/rea";
    changelog = "https://github.com/morluto/rea/releases/tag/rea-agents-${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ johnrtitor ];
    mainProgram = "rea";
  };
})
