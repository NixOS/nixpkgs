{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
  pytestCheckHook,
  pyyaml,
}:

buildPythonPackage (finalAttrs: {
  pname = "xacro";
  version = "2.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ros";
    repo = "xacro";
    tag = finalAttrs.version;
    hash = "sha256-xYFwVM5qpy2/cYKtcf/v5sSlL2e/taIC4IQ48ZiRxiw=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  # The GitHub tarball has no .git directory for setuptools-scm to read.
  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;

  dependencies = [ pyyaml ];

  nativeCheckInputs = [ pytestCheckHook ];

  # The test suite resolves its fixtures relative to the test directory and
  # invokes the ``xacro`` console script.
  preCheck = ''
    cd test
    export PATH="$out/bin:$PATH"
  '';

  disabledTests = [
    # Needs ament_index_python, which is not packaged in nixpkgs.
    "test_pr2"
    "test_substitution_args_find"
  ];

  pythonImportsCheck = [ "xacro" ];

  meta = {
    description = "Macro language for XML, used to simplify robot descriptions";
    homepage = "https://github.com/ros/xacro";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.fluffy-den ];
    mainProgram = "xacro";
  };
})
