{
  lib,
  aiosendspin,
  buildPythonPackage,
  fetchFromGitHub,
  mpris-api,
  pyprojectVersionPatchHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiosendspin-mpris";
  version = "3.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "abmantis";
    repo = "aiosendspin-mpris";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bR7vlBYUZ7jrzlrEXaoV0h6T6Q4CmySuGSlCySvU9hA=";
  };

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  pythonRelaxDeps = [ "aiosendspin" ];

  build-system = [ setuptools ];

  dependencies = [
    aiosendspin
    mpris-api
  ];

  pythonImportsCheck = [ "aiosendspin_mpris" ];

  # Module has no tests
  doCheck = false;

  meta = {
    description = "MPRIS integration for aiosendspin";
    homepage = "https://github.com/abmantis/aiosendspin-mpris";
    changelog = "https://github.com/abmantis/aiosendspin-mpris/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
