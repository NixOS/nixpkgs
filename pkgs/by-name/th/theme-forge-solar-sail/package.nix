{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_22,
  python3,
  runCommand,
  versionCheckHook,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "theme-forge-solar-sail";
  version = "0.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Knowledge-Forge-AI";
    repo = "theme-forge-solar-sail";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KqhwZAuTRcL4J0JERVbGATWJM9rNTj1Mz8iPXXAYryM=";
  };

  npmDepsHash = "sha256-fpuicjhioNDqtXsLCryjaI90Wk5abhHAiX6mysmWdSg=";

  nodejs = nodejs_22;

  npmFlags = [ "--ignore-scripts" ];

  makeWrapperArgs = [
    "--unset"
    "NODE_PATH"
    "--unset"
    "NODE_OPTIONS"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests.smoke = runCommand "${finalAttrs.pname}-smoke-test" { } ''
      export HOME="$TMPDIR"
      ${lib.getExe python3} ${./smoke-test.py} ${finalAttrs.finalPackage} ${finalAttrs.version}
      touch "$out"
    '';
  };

  meta = {
    description = "Tailwind v4 and shadcn/ui application theme compiler and CLI";
    homepage = "https://github.com/Knowledge-Forge-AI/theme-forge-solar-sail";
    changelog = "https://github.com/Knowledge-Forge-AI/theme-forge-solar-sail/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ lair001 ];
    mainProgram = "tfss";
    platforms = nodejs_22.meta.platforms;
  };
})
