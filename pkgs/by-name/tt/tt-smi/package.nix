{
  lib,
  python3Packages,
  fetchFromGitHub,
  pre-commit,
  versionCheckHook,
  tt-umd,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "tt-smi";
  version = "6.8.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tenstorrent";
    repo = "tt-smi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+NBoKdvoMTQt/1uMxRoYmHsL/kygWXrl3t7IJ5vIigA=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    distro
    elasticsearch
    pydantic
    pyluwen
    rich
    textual
    pre-commit
    importlib-resources
    tt-tools-common
    setuptools
    tomli
    tt-umd
  ];

  pythonRelaxDeps = [
    "tt-umd"
    "pyluwen"
  ];

  nativeCheckInputs = [ versionCheckHook ];

  # Fails due to having no tests
  dontUsePytestCheck = true;

  meta = {
    mainProgram = "tt-smi";
    description = "Tenstorrent console based hardware information program";
    homepage = "https://github.com/tenstorrent/tt-smi";
    changelog = "https://github.com/tenstorrent/tt-smi/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    teams = [ lib.teams.tenstorrent ];
    maintainers = with lib.maintainers; [ RossComputerGuy ];
    license = lib.licenses.asl20;
  };
})
