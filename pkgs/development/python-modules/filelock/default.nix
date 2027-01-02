{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-fancy-pypi-readme,
  hatch-vcs,
  hatchling,
  pytest-asyncio,
  pytest-mock,
  pytest-timeout,
  pytestCheckHook,
  stdenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "filelock";
  version = "4.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tox-dev";
    repo = "filelock";
    tag = finalAttrs.version;
    hash = "sha256-cA1++e9E/qOjG3TJDrOnOEJc/Bv2rQqx5vcvQ7X2ZAI=";
  };

  postPatch =
    # adding python-sbom to build-system would cause infinite recursion
    ''
      substituteInPlace pyproject.toml \
        --replace-fail '"python-sbom-backend>=0.1",' "" \
        --replace-fail 'build-backend = "python_sbom_backend:hatchling"' 'build-backend = "hatchling.build"'
    '';

  build-system = [
    hatch-fancy-pypi-readme
    hatchling
    hatch-vcs
  ];

  nativeCheckInputs = [
    pytest-asyncio
    pytest-mock
    pytest-timeout
    pytestCheckHook
  ];

  pythonImportsCheck = [ "filelock" ];

  disabledTestPaths = [
    # Circular dependency with virtualenv
    "tests/test_installed_package.py"
  ];

  disabledTests = [
    # tries to create a hard link from /build to /tmp:
    #     OSError: [Errno 18] Invalid cross-device link
    "test_read_write_lock_checks_owner_of_reused_probe"
  ];

  doCheck = !stdenv.hostPlatform.isFreeBSD;

  meta = {
    changelog = "https://github.com/tox-dev/filelock/blob/${finalAttrs.src.tag}/docs/changelog.rst";
    description = "Platform independent file lock for Python";
    homepage = "https://github.com/benediktschmitt/py-filelock";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
