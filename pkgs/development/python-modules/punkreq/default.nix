{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  httpunk,
  pytestCheckHook,
  pytest-asyncio,
  trustme,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "punkreq";
  version = "0.4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gi0baro";
    repo = "punkreq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yXMN+pJfdsdqj5f95gE+o5wrXEEzJoPK2BzVHpIzim8=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    httpunk
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-asyncio
    trustme
  ];

  preCheck = ''
    rm -rf punkreq/
  '';

  pythonImportsCheck = [
    "punkreq"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "An async HTTP client on top of httpunk";
    homepage = "https://github.com/gi0baro/punkreq";
    changelog = "https://github.com/gi0baro/punkreq/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ pbsds ];
  };
})
