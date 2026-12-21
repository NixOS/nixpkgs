{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  click,
  msgspec,
  pexpect,
  pyyaml,
  jupyter-client,
  pytestCheckHook,
  ipykernel,
}:

buildPythonPackage (finalAttrs: {
  pname = "repl-session";
  version = "0.3.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "entangled";
    repo = "repl-session";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8Uz2hj/WcMQYKGYk/UobiMVwG4TPPWlp9PsavTRA5Bs=";
  };

  build-system = [ setuptools ];

  dependencies = [
    click
    msgspec
    pexpect
    pyyaml
  ];

  optional-dependencies = {
    jupyter = [ jupyter-client ];
  };

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "repl_session"
  ];

  meta = {
    description = "Runs a session with a Read-Eval-Print-Loop (REPL)";
    homepage = "https://github.com/entangled/repl-session";
    changelog = "https://github.com/entangled/repl-session/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ mjm ];
    mainProgram = "repl-session";
  };
})
