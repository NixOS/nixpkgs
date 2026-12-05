{
  lib,
  fetchFromGitHub,
  python3Packages,
  versionCheckHook,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "freehand";
  version = "0.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "FreeHand";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BxcvLk2qGXoet5gYE9Y9bIMOoUaU83xaHAmJEfzDD/o=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    (anthropic.overrideAttrs (prev: {
      version = "1.17.0";
      src = fetchFromGitHub {
        owner = "anthropics";
        repo = "anthropic-sdk-python";
        tag = "v1.17.0";
        hash = "sha256-A4MOxZKCsc9LFiVDH1pL6ejDchOopJ4jHQiZQAwfbVU=";
      };
      disabledTests =
        prev.disabledTests
        ++ lib.optionals stdenv.hostPlatform.isDarwin [
          # error while attempting to bind on address ('127.0.0.1', 0): [errno 1] operation not permitted
          "test_async_dropped_stream"
        ];
    }))
    prompt-toolkit
    rich
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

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
