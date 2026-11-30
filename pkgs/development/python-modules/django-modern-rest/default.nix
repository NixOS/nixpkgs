{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  python,
  pythonOlder,
  runCommand,

  # build-system
  hatchling,
  hatch-fancy-pypi-readme,

  # dependencies
  django,
  typing-extensions,

  # optional-dependencies
  msgspec,
  pydantic,
  pydantic-extra-types,
  pyjwt,
  openapi-spec-validator,
  polyfactory,
  pyyaml,
  attrs,

  # tests
  dirty-equals,
  dj-database-url,
  django-allauth,
  django-csp,
  faker,
  freezegun,
  inline-snapshot,
  orjson,
  phonenumbers,
  punq,
  pytestCheckHook,
  pytest-asyncio,
  pytest-django,
  pytest-freezer,
  pytest-randomly,
  pytest-timeout,
  pytest-xdist,
  syrupy,
  xmltodict,
}:

buildPythonPackage (finalAttrs: {
  pname = "django-modern-rest";
  version = "0.17.0";
  pyproject = true;

  disabled = pythonOlder "3.11";

  src = fetchFromGitHub {
    owner = "wemake-services";
    repo = "django-modern-rest";
    tag = finalAttrs.version;
    hash = "sha256-7FaD9gvWE4OWaJq8m8DIVk6I49a6jDjoF5CUjRCyZdA=";
  };

  patches = lib.optionals (lib.versionAtLeast django-allauth.version "65.22") [
    (fetchpatch {
      name = "django-allauth-65.22-compat.patch";
      url = "https://github.com/wemake-services/django-modern-rest/commit/be0395cc59697e10eaebea2d1892ea72a34c3b96.patch?full_index=1";
      includes = [ "dmr/security/allauth/auth.py" ];
      hash = "sha256-GzZMdmjVIM3kwjqIDeQvnggvDjYuirFzrRgwuzn715k=";
    })
  ];

  postPatch = ''
    # xmltodict-rs is not packaged in nixpkgs; xmltodict is API-compatible
    # for the parse/unparse calls used here.
    substituteInPlace \
      tests/infra/xml_format.py \
      django_test_app/server/apps/negotiations/views.py \
      --replace-fail "import xmltodict_rs as xmltodict" "import xmltodict"
  '';

  build-system = [
    hatchling
    hatch-fancy-pypi-readme
  ];

  dependencies = [
    django
    typing-extensions
  ];

  # The wheel only includes the project's own license.
  postInstall = ''
    install -Dm644 licenses/*.txt -t "$out/share/doc/${finalAttrs.pname}/licenses"
  '';

  optional-dependencies = {
    msgspec = [ msgspec ];
    # The timezone extra only adds tzdata on Windows.
    pydantic = [
      pydantic
      pydantic-extra-types
    ]
    ++ pydantic.optional-dependencies.email;
    jwt = [ pyjwt ] ++ pyjwt.optional-dependencies.crypto;
    openapi = [
      openapi-spec-validator
      polyfactory
      pyyaml
    ];
    attrs = [
      msgspec
      attrs
    ];
  };

  nativeCheckInputs = [
    dirty-equals
    dj-database-url
    django-allauth
    django-csp
    faker
    freezegun
    inline-snapshot
    phonenumbers
    punq
    pytestCheckHook
    pytest-asyncio
    pytest-django
    pytest-freezer
    pytest-randomly
    pytest-timeout
    pytest-xdist
    syrupy
    xmltodict
  ]
  ++ lib.optional (python.implementation == "cpython" && pythonOlder "3.14") orjson
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  enabledTestPaths = [ "tests" ];

  pytestFlags = [
    # Coverage and tracecov are only needed for upstream's CI.
    "--override-ini"
    "addopts="
  ];

  disabledTestPaths = [
    # Schema fuzzing requires schemathesis, which is not packaged in nixpkgs.
    "tests/test_integration/test_openapi/test_schema.py"
    # These integration tests need Docker to start Redis containers.
    "tests/test_integration/test_throttling"
  ];

  disabledTests = [
    # These XML rendering checks expect xmltodict-rs whitespace.
    "test_sse_negotiation"
    # error message for invalid XML differs between xmltodict (expat) and
    # xmltodict-rs ("unclosed token" vs "unclosed element(s) found")
    "test_negotiation_invalid_xml"
  ];

  pythonImportsCheck = [ "dmr" ];

  passthru.tests.smoke =
    runCommand "django-modern-rest-smoke-test"
      {
        nativeBuildInputs = [
          (python.withPackages (
            _: [ finalAttrs.finalPackage ] ++ finalAttrs.passthru.optional-dependencies.msgspec
          ))
        ];
      }
      ''
        python ${./smoke-test.py}
        touch "$out"
      '';

  meta = {
    changelog = "https://github.com/wemake-services/django-modern-rest/releases/tag/${finalAttrs.version}";
    description = "Modern REST framework for Django with types and async support";
    homepage = "https://github.com/wemake-services/django-modern-rest";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      obfuscatedCode # Bundled, minified OpenAPI UI assets.
    ];
    license =
      with lib.licenses;
      AND [
        mit
        asl20
      ];
    maintainers = with lib.maintainers; [ sesav ];
  };
})
