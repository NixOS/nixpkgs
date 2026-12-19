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
  version = "0.12.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mastermc0";
    repo = "meteoalarmapi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xXZnovMDX4YJGfi6XM9CEX5q/wZ8WHmwDr9+084SSY0=";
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
