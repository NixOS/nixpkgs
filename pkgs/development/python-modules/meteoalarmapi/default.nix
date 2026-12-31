{
  lib,
  aiohttp,
  aioresponses,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  requests,
  requests-mock,
}:

buildPythonPackage (finalAttrs: {
  pname = "meteoalarmapi";
  version = "0.13.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mastermc0";
    repo = "meteoalarmapi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1zQ2flLXNO69E2m2C8AL+TtGnBY7HmtVymmxR73lM3g=";
  };

  build-system = [ hatchling ];

  dependencies = [
    requests
  ];

  optional-dependencies = {
    async = [ aiohttp ];
  };

  nativeCheckInputs = [
    aioresponses
    pytestCheckHook
    requests-mock
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pythonImportsCheck = [ "meteoalarmapi" ];

  meta = {
    description = "Python library for European weather alerts from MeteoAlarm.org";
    homepage = "https://github.com/mastermc0/meteoalarmapi";
    changelog = "https://github.com/mastermc0/meteoalarmapi/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
