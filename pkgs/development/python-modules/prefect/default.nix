{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonAtLeast,
  pythonOlder,

  # build-system
  hatchling,
  versioningit,

  # dependencies
  aiosqlite,
  alembic,
  apprise,
  asyncpg,
  click,
  cryptography,
  cyclopts,
  dateparser,
  docker,
  jinja2,
  jinja2-humanize-extension,
  pytz,
  readchar,
  redis,
  sqlalchemy,
  # client dependencies:
  amplitude-analytics,
  anyio,
  asgi-lifespan,
  cachetools,
  certifi,
  cloudpickle,
  coolname,
  exceptiongroup,
  fastapi,
  fsspec,
  graphviz,
  griffe,
  httpcore,
  httpx,
  humanize,
  jsonpatch,
  jsonschema,
  opentelemetry-api,
  packaging,
  pathspec,
  pluggy,
  prometheus-client,
  pydantic,
  pydantic-core,
  pydantic-extra-types,
  pydantic-settings,
  pydocket,
  python-dateutil,
  python-slugify,
  pyyaml,
  rfc3339-validator,
  rich,
  ruamel-yaml,
  ruamel-yaml-clib,
  semver,
  sniffio,
  starlette,
  toml,
  typing-extensions,
  uvicorn,
  websockets,
  pendulum,
  whenever,

  # optional-dependencies
  # buildx:
  python-on-whales,
  # bundles:
  uv,
  # otel:
  opentelemetry-distro,
  opentelemetry-exporter-otlp,
  opentelemetry-instrumentation,
  opentelemetry-instrumentation-logging,
  opentelemetry-instrumentation-system-metrics,
  opentelemetry-test-utils,

  # tests
  boto3,
  moto,
  numpy,
  opentelemetry-sdk,
  pytest-asyncio,
  pytest-env,
  pytest-timeout,
  pytest-xdist,
  pytestCheckHook,
  respx,
  watchfiles,
  writableTmpDirAsHomeHook,
  yamllint,

  # passthru
  nixosTests,
  nix-update-script,

  writeShellScriptBin,
}:

buildPythonPackage (finalAttrs: {
  pname = "prefect";
  version = "3.9.9";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PrefectHQ";
    repo = "prefect";
    tag = finalAttrs.version;
    hash = "sha256-xEhFVQn3jyRC6vYQTrqOgIdt1KeFNjFgKNINW1NYg20=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail \
        'default-version = "3.9.0+nogit"' \
        'default-version = "${finalAttrs.version}"'
  ''
  + lib.optionalString finalAttrs.finalPackage.doCheck ''
    substituteInPlace src/prefect/__init__.py \
      --replace-fail \
        '__development_base_path__: pathlib.Path = __module_path__.parents[1]' \
        '__development_base_path__: pathlib.Path = pathlib.Path("${finalAttrs.src}")'
  '';

  pythonRelaxDeps = [
    # Match botocore/aiobotocore, which also relax their dateutil <3 pins:
    # https://github.com/PrefectHQ/prefect/pull/23826
    "python-dateutil"
  ];

  nativeBuildInputs = [
    # versioningit: NotVCSError: Git not installed; assuming this isn't a Git repository
    (writeShellScriptBin "git" "false")

    # prefect wants to create ~/.prefect on import, which pythonImportsCheck triggers
    writableTmpDirAsHomeHook
  ];

  build-system = [
    hatchling
    versioningit
  ];

  dependencies = [
    aiosqlite
    alembic
    apprise
    asyncpg
    click
    cryptography
    cyclopts
    dateparser
    docker
    jinja2
    jinja2-humanize-extension
    pytz
    readchar
    redis
    sqlalchemy
    # client dependencies
    amplitude-analytics
    anyio
    asgi-lifespan
    cachetools
    certifi
    cloudpickle
    coolname
    exceptiongroup
    fastapi
    fsspec
    graphviz
    griffe
    httpcore
    httpx
    humanize
    jsonpatch
    jsonschema
    opentelemetry-api
    packaging
    pathspec
    pluggy
    prometheus-client
    pydantic
    pydantic-core
    pydantic-extra-types
    pydantic-settings
    pydocket
    python-dateutil
    python-slugify
    pyyaml
    rfc3339-validator
    rich
    ruamel-yaml
    ruamel-yaml-clib
    semver
    sniffio
    starlette
    toml
    typing-extensions
    uvicorn
    websockets
  ]
  ++ sqlalchemy.optional-dependencies.asyncio
  ++ httpx.optional-dependencies.http2
  ++ lib.optionals (pythonOlder "3.13") [
    pendulum
  ]
  ++ lib.optionals (pythonAtLeast "3.13") [
    whenever
  ];

  optional-dependencies = {
    aws = [
      # prefect-aws
    ];
    azure = [
      # prefect-azure
    ];
    bitbucket = [
      # prefect-bitbucket
    ];
    buildx = [
      python-on-whales
    ];
    bundles = [
      uv
    ];
    dask = [
      # prefect-dask
    ];
    databricks = [
      # prefect-databricks
    ];
    dbt = [
      # prefect-dbt
    ];
    docker = [
      # prefect-docker
    ];
    email = [
      # prefect-email
    ];
    gcp = [
      # prefect-gcp
    ];
    github = [
      # prefect-github
    ];
    gitlab = [
      # prefect-gitlab
    ];
    kubernetes = [
      # prefect-kubernetes
    ];
    otel = [
      opentelemetry-distro
      opentelemetry-exporter-otlp
      opentelemetry-instrumentation
      opentelemetry-instrumentation-logging
      opentelemetry-instrumentation-system-metrics
      opentelemetry-test-utils
    ];
    ray = [
      # prefect-ray
    ];
    redis = [
      # prefect-redis
    ];
    shell = [
      # prefect-shell
    ];
    slack = [
      # prefect-slack
    ];
    snowflake = [
      # prefect-snowflake
    ];
    sqlalchemy = [
      # prefect-sqlalchemy
    ];
  };

  # FIXME: build killed at ~30%

  doCheck = false;
  nativeCheckInputs = [
    boto3
    moto
    numpy
    opentelemetry-sdk
    opentelemetry-test-utils
    pytest-asyncio
    pytest-env
    pytest-timeout
    pytest-xdist
    pytestCheckHook
    respx
    uv
    uvicorn
    watchfiles
    writableTmpDirAsHomeHook
    yamllint
  ];

  passthru = {
    tests = {
      inherit (nixosTests) prefect;
    };

    # Upstream publishes every pre‐release (3.8.4.dev1, …) as a GitHub release,
    # so restrict the updater to plain three‐component stable tags.
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^(\\d+\\.\\d+\\.\\d+)$"
      ];
    };
  };

  meta = {
    description = "Workflow orchestration framework for building resilient data pipelines in Python";
    homepage = "https://github.com/PrefectHQ/prefect";
    changelog = "https://github.com/PrefectHQ/prefect/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      happysalada
      mrmebelman
    ];
    mainProgram = "prefect";
  };
})
