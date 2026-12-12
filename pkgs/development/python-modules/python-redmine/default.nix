{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  requests,
  pytest-cov-stub,
  pytestCheckHook,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-redmine";
  version = "2.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "maxtepkeev";
    repo = "python-redmine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VgTiD4iC5FfrTlLaOz6IvQDs4NQM7HDVP5CNBnBP0vk=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    requests
  ];

  nativeCheckInputs = [
    pytest-cov-stub
    pytestCheckHook
  ];

  pythonImportsCheck = [ "redminelib" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Library for communicating with a Redmine project management application";
    homepage = "https://github.com/maxtepkeev/python-redmine";
    changelog = "https://github.com/maxtepkeev/python-redmine/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      Luflosi
    ];
  };
})
