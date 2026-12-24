{
  stdenv,
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hatch-fancy-pypi-readme,
  hatch-vcs,
  colorlog,
  jinja2,
  lxml,
  pygments,
  addBinToPathHook,
  writableTmpDirAsHomeHook,
  pytestCheckHook,
  pytest-check,
  pytest-env,
  pytest-timeout,
  pytest-xdist,
  yaxmldiff,
  cmake,
  ninja,
  nox,
  gitMinimal,
}:

buildPythonPackage (finalAttrs: {
  pname = "gcovr";
  version = "8.9";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gcovr";
    repo = "gcovr";
    tag = finalAttrs.version;
    hash = "sha256-+Td58+YAOYv35d+OKnHBF2lYEkWHqVoHOqmPAY6zezg=";
  };

  build-system = [
    hatchling
    hatch-fancy-pypi-readme
    hatch-vcs
  ];

  # pythonRelaxDeps do not work on pyproject.toml
  preBuild = ''
    substituteInPlace pyproject.toml \
      --replace-fail "hatchling==1.27.0" "hatchling"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-fancy-pypi-readme==25.1.0" "hatch-fancy-pypi-readme"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-vcs==0.5.0" "hatch-vcs"
  '';

  dependencies = [
    colorlog
    jinja2
    lxml
    pygments
  ];

  pythonImportsCheck = [
    "gcovr"
    "gcovr.configuration"
  ];

  preCheck =
    let
      cov =
        if stdenv.cc.isClang then
          lib.getExe' stdenv.cc.cc.libllvm "llvm-cov"
        else
          lib.getExe' stdenv.cc.cc "gcov";
    in
    ''
      rm -rf src # this causes some pycache issues
      rm -rf admin/bump_version.py

      patchShebangs tests

      substituteInPlace tests/conftest.py --replace-fail \
        'GCOV = [CC.parent / CC.name.replace("clang", "llvm-cov").replace("gcc", "gcov")]' \
        'GCOV = [Path("${cov}")]'
    '';

  nativeCheckInputs = [
    addBinToPathHook
    writableTmpDirAsHomeHook
    pytestCheckHook
    pytest-check
    pytest-env
    pytest-timeout
    pytest-xdist
    yaxmldiff
    cmake
    ninja
    nox
    gitMinimal
  ];

  dontUseCmakeConfigure = true; # cmake is invoked within the tests

  # mess with the compiler output, and thus the tests
  hardeningDisable = [ "fortify" ];

  disabledTests = [
    # expect upstream WORKDIR setup `/gcovr`, test hashes use abspath
    "test_different_branches"
  ];

  disabledTestPaths = lib.optionals stdenv.hostPlatform.isDarwin [
    # conftest picks clang reference that cause differences
    "tests/noncode/test_noncode.py::test"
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
