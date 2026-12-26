{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,

  # build-system
  hatchling,

  # dependencies
  anyio,

  # optional dependencies
  itsdangerous,
  jinja2,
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
  version = "1.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Kludex";
    repo = "starlette";
    tag = version;
    hash = "sha256-5/gQtC0JbQM7eSQeu2aVJtD63v4LjnbSSC0jF96e958=";
  };

  patches = [
    ./CVE-2026-155725.patch
    (fetchpatch {
      name = "CVE-2026-155940.patch";
      url = "https://github.com/Kludex/starlette/commit/a021cf82f5ba18beba9218c120ee4101fdfffaef.patch";
      hash = "sha256-64Q8ENRwqTLmN9+ACJwzvgUCjzq/fF96bhxEjYjZVXg=";
    })
    (fetchpatch {
      name = "CVE-2026-152758.patch";
      url = "https://github.com/Kludex/starlette/commit/0fad45dd4cb5d13e34aee2b58d5f8fbd72e3c64d.patch";
      hash = "sha256-8mB7CVp1XRUSGZ5dsZAeOQGfdxjEIOG6p1q1ol0H3n4=";
    })
    (fetchpatch {
      name = "CVE-2026-156195.patch";
      url = "https://github.com/Kludex/starlette/commit/d15d13d2e5fc169c86195f8dcd822c4bbd1be7d0.patch";
      hash = "sha256-6cH2gdZc0mWdT/GOIv3DnKi4RDyHYva9aXQRbXnPZaw=";
    })
  ];

  build-system = [ hatchling ];

  dependencies = [ anyio ];

  optional-dependencies.full = [
    itsdangerous
    jinja2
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
    changelog = "https://github.com/Kludex/starlette/blob/${src.tag}/docs/release-notes.md";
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
