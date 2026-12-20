{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
  nodejs,
  versionCheckHook,
}:

let
  inherit (stdenv) buildPlatform hostPlatform;

  canExecute = buildPlatform.canExecute hostPlatform;
in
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

  # Rolldown runs on the build platform. Select host binaries when pruning
  # the production dependencies after compilation.
  npmPruneFlags = lib.optionals (buildPlatform != hostPlatform) (
    [
      "--cpu=${hostPlatform.node.arch}"
      "--os=${hostPlatform.node.platform}"
    ]
    ++ lib.optional hostPlatform.isLinux "--libc=${hostPlatform.libc}"
  );

  npmBuildScript = "compile";

  postBuild = ''
    npm run artifacts:skills
  '';

  postInstall = lib.optionalString (buildPlatform != hostPlatform) ''
    # The npm setup hook patches dependency scripts to use the build-time Node.
    patchShebangs --host --update "$out/lib/node_modules/rea-agents/node_modules"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = canExecute;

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
