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
  version = "3.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "abmantis";
    repo = "aiosendspin-mpris";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fWhpTClyvbfRBijp2U7w/iKg2jU9hnSJWiLzUrQFs+0=";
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
