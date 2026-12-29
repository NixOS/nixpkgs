{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonOlder,

  # build-system
  hatchling,
  hatch-vcs,

  # dependencies
  blake3,
  fastapi,
  tracerite,
  uvicorn,
  zstandard,

  # tests
  msgspec,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastapi-vue";
  version = "1.8.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "LeoVasanko";
    repo = "fastapi-vue-setup";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ekQTDiVwEygMX1Il4KmKZd/ieOpnlIc6Z2vvNWnleBo=";
  };

  sourceRoot = "${finalAttrs.src.name}/fastapi-vue";

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    blake3
    fastapi
    tracerite
    uvicorn
    zstandard
  ];

  nativeCheckInputs = [
    msgspec
    pytestCheckHook
  ];

  pythonImportsCheck = [ "fastapi_vue" ];

  meta = {
    description = "Runtime support for projects created with fastapi-vue-setup";
    homepage = "https://vasanko.com/coders/fullstack";
    license = lib.licenses.publicDomain;
    maintainers = with lib.maintainers; [ LeoVasanko ];
  };
})
