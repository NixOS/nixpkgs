{
  lib,
  fetchFromGitHub,
  python3Packages,
  versionCheckHook,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "freehand";
  version = "0.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "FreeHand";
    tag = "v${finalAttrs.version}";
    hash = "sha256-n+oRhY0WNkGKYyriPGnq0i6Kh4jJxECVYbnAVgxsaRc=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    anthropic_1
    pillow
    prompt-toolkit
    rich
  ];

  optional-dependencies = with python3Packages; {
    vertex = [ google-auth ] ++ google-auth.optional-dependencies.requests;
  };

  meta = {
    description = "Agent harness that leaves the decisions to the model";
    mainProgram = "freehand";
    homepage = "https://microsoft.github.io/FreeHand/";
    changelog = "https://github.com/microsoft/FreeHand/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ EpicEric ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
