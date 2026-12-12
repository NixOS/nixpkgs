{
  lib,
  python3Packages,
  fetchFromGitHub,
  gh,
  python3,
  runCommand,
  versionCheckHook,
  nix-update-script,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "release-starport-9";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Knowledge-Forge-AI";
    repo = "release-starport-9";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o6svzEH4tF9yg7ES0QZiSEIQonBOy+mXsBWsu+dfvvk=";
  };

  # Upstream pins the exact flit_core release it qualified with.
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"flit_core==4.2.0"' '"flit_core"'
  '';

  # The in-tree backend (packaging/rs9_build.py) stages the curated CLI
  # modules and then delegates to flit_core.
  build-system = [ python3Packages.flit-core ];

  # `rs9 instance github` drives the GitHub CLI. Suffixing keeps a gh the
  # user already has on PATH in front of this one.
  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [ gh ])
  ];

  pythonImportsCheck = [ "rs9" ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests.smoke = runCommand "${finalAttrs.pname}-smoke-test" { } ''
      export HOME="$TMPDIR"
      ${lib.getExe python3} ${./smoke-test.py} ${finalAttrs.finalPackage} ${finalAttrs.version} ${finalAttrs.src}
      touch "$out"
    '';
  };

  meta = {
    description = "Offline release-configuration validation and publication-intent CLI";
    homepage = "https://github.com/Knowledge-Forge-AI/release-starport-9";
    changelog = "https://github.com/Knowledge-Forge-AI/release-starport-9/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ lair001 ];
    mainProgram = "rs9";
  };
})
