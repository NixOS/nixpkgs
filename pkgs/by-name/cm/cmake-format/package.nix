{
  lib,
  python3Packages,
  fetchFromGitHub,
  versionCheckHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "cmake-format";
  version = "0.6.13";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cheshirekow";
    repo = "cmake_format";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bJMO+ijy1kUzGrmrUbkETsUpMU5rYE9KOksRqMt7CYs=";
  };

  postPatch =
    # setup.py calls setup() 5 times (cmakelang, cmake-annotate, cmake-format,
    # cmake-lint, cmake-parse), which is incompatible with PEP 517 builds.
    # Keep only the first setup() call, which contains all the code and console
    # script entry points, and rename the distribution to cmake-format.
    # The Python module name remains cmakelang.
    ''
      awk '/^setup\(/ { count++; if (count == 2) exit } { print }' setup.py > setup.py.tmp
      mv setup.py.tmp setup.py
    ''
    # Otherwise, pythonMetadataCheckPhase fails with:
    #   No package metadata was found for cmake-format
    + ''
      substituteInPlace setup.py \
        --replace-fail \
          'name="cmakelang"' \
          'name="cmake-format"'
    '';

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    jinja2
    pyyaml
    six
  ];

  pythonImportsCheck = [ "cmakelang" ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  meta = {
    description = "Source code formatter for cmake listfiles";
    homepage = "https://github.com/cheshirekow/cmake_format";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ tobim ];
    mainProgram = "cmake-format";
  };
})
