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
  pname = "theme-forge-stellar-loom";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Knowledge-Forge-AI";
    repo = "theme-forge-stellar-loom";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Zdnf3wyF6tVpWfHj+wb9OliWSFtJVZhlmJ0V0XwSdps=";
  };

  npmDepsHash = "sha256-spYJ6KrT/CI4OVy2FPxUu8g367TTLkAH2FKUOX9VSQ4=";

  nodejs = nodejs_22;

  npmFlags = [ "--ignore-scripts" ];

  # The catalog compiler verifies the SHA-256 of every installed dist/*.js and
  # bin/*.js file against dist/catalog-build-evidence.json at runtime.
  postBuild = ''
    node tools/build-catalog-evidence.mjs
  '';

  # Rewriting the bin/*.js shebangs would invalidate that evidence; the
  # wrappers invoke Node directly, so the shebangs are not used.
  dontPatchShebangs = true;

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
    description = "Starlight theme-builder backend, library, and CLI";
    homepage = "https://github.com/Knowledge-Forge-AI/theme-forge-stellar-loom";
    changelog = "https://github.com/Knowledge-Forge-AI/theme-forge-stellar-loom/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ lair001 ];
    mainProgram = "tfsl";
    platforms = nodejs_22.meta.platforms;
  };
})
