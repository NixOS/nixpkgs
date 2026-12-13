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
  version = "4.3.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tox-dev";
    repo = "filelock";
    tag = finalAttrs.version;
    hash = "sha256-AI4N1G4CMdUnpzlvcCUCzqQmzK/TsdBl9c/Y3GHKHm4=";
  };

  postPatch =
    # adding python-sbom to build-system would cause infinite recursion
    ''
      substituteInPlace pyproject.toml \
        --replace-fail '"python-sbom[hatch]>=0.1.2",' "" \
        --replace-fail 'build.hooks.python-sbom = {}' ""
    ''
    # 100 threads + FS access, potential for high pressure on low-parallelism systems
    # https://github.com/tox-dev/filelock/pull/1201
    # Remove when version >= 4.5.2
    + ''
      substituteInPlace tests/core/test_threading.py \
        --replace-fail '@pytest.mark.timeout(60)' '@pytest.mark.timeout(180)'
    ''
    # Add support for atomic file exchanges on powerpc64-linux
    # https://github.com/tox-dev/filelock/pull/1205
    # Remove when version >= 4.5.3
    + ''
      substituteInPlace src/filelock/_filesystem/_exchange.py \
        --replace-fail '"ppc64le": 357,' '"ppc64": 357, "ppc64le": 357,'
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
