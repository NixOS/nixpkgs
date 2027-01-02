{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  django,
  djangorestframework,
  orjson,
}:

buildPythonPackage (finalAttrs: {
  pname = "drf-orjson-renderer";
  version = "2.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "brianjbuck";
    repo = "drf_orjson_renderer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hpxaCHBBvT4zWYngrxdj1tyqtVMdX81TmEucgvxfXm0=";
  };

  build-system = [ setuptools ];

  doCheck = false; # Tests are broken upstream (https://github.com/brianjbuck/drf_orjson_renderer/pull/26)
  dependencies = [
    django
    djangorestframework
    orjson
  ];

  pythonImportsCheck = [ "drf_orjson_renderer" ];

  meta = {
    changelog = "https://github.com/brianjbuck/drf_orjson_renderer/releases/tag/${finalAttrs.src.tag}";
    description = "JSON renderer and parser for Django Rest Framework using the orjson library";
    homepage = "https://github.com/brianjbuck/drf_orjson_renderer";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jvanbruegge ];
  };
})
