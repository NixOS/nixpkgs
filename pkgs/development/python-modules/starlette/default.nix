{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,
  uv-dynamic-versioning,

  # dependencies
  anyio,

  # optional dependencies
  itsdangerous,
  jinja2,
  opentelemetry-api,
  python-multipart,
  pyyaml,
  httpx,
  httpx2,

  # tests
  blockbuster,
  opentelemetry-sdk,
  pytestCheckHook,
  trio,

  # reverse dependencies
  fastapi,
}:

buildPythonPackage rec {
  pname = "starlette";
  version = "1.11.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Kludex";
    repo = "starlette";
    tag = version;
    hash = "sha256-CFaFTJc3qemzCW8VJpZWmli9xwGG3FY8b1O/Sk2yx84=";
  };

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies = [ anyio ];

  optional-dependencies.full = [
    itsdangerous
    jinja2
    opentelemetry-api
    python-multipart
    pyyaml
    httpx
    httpx2
  ];

  nativeCheckInputs = [
    blockbuster
    opentelemetry-sdk
    pytestCheckHook
    trio
  ]
  ++ lib.concatAttrValues optional-dependencies;

  pythonImportsCheck = [ "starlette" ];

  passthru.tests = {
    inherit fastapi;
  };

  meta = {
    changelog = "https://github.com/Kludex/starlette/releases/tag/${src.tag}";
    downloadPage = "https://github.com/Kludex/starlette";
    homepage = "https://starlette.dev";
    description = "Little ASGI framework that shines";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      booxter
      wd15
    ];
  };
}
