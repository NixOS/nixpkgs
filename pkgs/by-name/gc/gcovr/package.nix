<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
{
  stdenv,
  lib,
  python3Packages,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
  gitMinimal,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "gcovr";
  version = "8.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gcovr";
    repo = "gcovr";
    tag = finalAttrs.version;
    hash = "sha256-v3jNODYD9qa3mwttfuldhhIHrfR5LcsZ+WNWiOWb35E=";
  };

  build-system = with python3Packages; [
    hatchling
    hatch-fancy-pypi-readme
    hatch-vcs
  ];

  # pythonRelaxDeps do not work on pyproject.toml
  preBuild = ''
    substituteInPlace pyproject.toml \
      --replace-fail "hatchling==1.26.3" "hatchling"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-fancy-pypi-readme==24.1.0" "hatch-fancy-pypi-readme>=24.1.0"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-vcs==0.4.0" "hatch-vcs>=0.4.0"
  '';

  dependencies = with python3Packages; [
    colorlog
    jinja2
    lxml
    pygments
  ];

  pythonImportsCheck = [
    "gcovr"
    "gcovr.configuration"
  ];

  preCheck = ''
    rm -rf src # this causes some pycache issues
    rm -rf admin/bump_version.py
    export CC_REFERENCE="gcc-${lib.versions.major stdenv.cc.version}"
  '';

  nativeCheckInputs = with python3Packages; [
    writableTmpDirAsHomeHook
    pytestCheckHook
    pytest-timeout
    yaxmldiff
    nox
    requests
    gitMinimal
  ];

  disabledTests = [
    # too fragile
    "test_build"
    "test_example"
    # assert 40 == 30 on log levels
    "test_multiple_output_formats_to_stdout"
    "test_multiple_output_formats_to_stdout_1"
  ];

  meta = {
    description = "Python script for summarizing gcov data";
    homepage = "https://www.gcovr.com/";
    changelog = "https://github.com/gcovr/gcovr/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license = lib.licenses.bsd0;
    maintainers = with lib.maintainers; [ sigmanificient ];
    mainProgram = "gcovr";
  };
})
<<<<<<< HEAD
=======
=======
{ python3Packages }:

python3Packages.toPythonApplication python3Packages.gcovr
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
{ python3Packages }:

python3Packages.toPythonApplication python3Packages.gcovr
=======
{
  stdenv,
  lib,
  python3Packages,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
  gitMinimal,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "gcovr";
  version = "8.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gcovr";
    repo = "gcovr";
    tag = finalAttrs.version;
    hash = "sha256-v3jNODYD9qa3mwttfuldhhIHrfR5LcsZ+WNWiOWb35E=";
  };

  build-system = with python3Packages; [
    hatchling
    hatch-fancy-pypi-readme
    hatch-vcs
  ];

  # pythonRelaxDeps do not work on pyproject.toml
  preBuild = ''
    substituteInPlace pyproject.toml \
      --replace-fail "hatchling==1.26.3" "hatchling"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-fancy-pypi-readme==24.1.0" "hatch-fancy-pypi-readme>=24.1.0"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-vcs==0.4.0" "hatch-vcs>=0.4.0"
  '';

  dependencies = with python3Packages; [
    colorlog
    jinja2
    lxml
    pygments
  ];

  pythonImportsCheck = [
    "gcovr"
    "gcovr.configuration"
  ];

  preCheck = ''
    rm -rf src # this causes some pycache issues
    rm -rf admin/bump_version.py
    export CC_REFERENCE="gcc-${lib.versions.major stdenv.cc.version}"
  '';

  nativeCheckInputs = with python3Packages; [
    writableTmpDirAsHomeHook
    pytestCheckHook
    pytest-timeout
    yaxmldiff
    nox
    requests
    gitMinimal
  ];

  disabledTests = [
    # too fragile
    "test_build"
    "test_example"
    # assert 40 == 30 on log levels
    "test_multiple_output_formats_to_stdout"
    "test_multiple_output_formats_to_stdout_1"
  ];

  meta = {
    description = "Python script for summarizing gcov data";
    homepage = "https://www.gcovr.com/";
    changelog = "https://github.com/gcovr/gcovr/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license = lib.licenses.bsd0;
    maintainers = with lib.maintainers; [ sigmanificient ];
    mainProgram = "gcovr";
  };
})
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
