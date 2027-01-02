{
  lib,
  aiohttp,
  buildPythonPackage,
  emoji,
  fetchFromGitHub,
  freezegun,
  tzdata,
  pdoc,
  pydantic,
  pyparsing,
  pytest-aiohttp,
  pytest-benchmark,
  pytestCheckHook,
  python-dateutil,
  pyyaml,
  setuptools,
  syrupy,
}:

buildPythonPackage (finalAttrs: {
  pname = "ical";
  version = "14.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "allenporter";
    repo = "ical";
    tag = finalAttrs.version;
    hash = "sha256-8EDTL3R6pQdd0EoQFMwXxuGae4d70pvyk7+toOg748E=";
  };

  build-system = [ setuptools ];

  dependencies = [
    python-dateutil
    tzdata
    pydantic
  ];

  optional-dependencies = {
    async = [ aiohttp ];
  };

  nativeCheckInputs = [
    emoji
    freezegun
    pdoc
    pyparsing
    pytest-aiohttp
    pytest-benchmark
    pytestCheckHook
    pyyaml
    syrupy
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pytestFlags = [ "--benchmark-disable" ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "ical" ];

  meta = {
    description = "Library for handling iCalendar";
    homepage = "https://github.com/allenporter/ical";
    changelog = "https://github.com/allenporter/ical/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
