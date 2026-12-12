{
  lib,
  a2a-sdk,
  aiohttp,
  alembic,
  anthropic,
  anyio,
  apscheduler,
  audioop-lts,
  aws-lc,
  azure-ai-contentsafety,
  azure-identity,
  azure-keyvault-secrets,
  azure-storage-blob,
  azure-storage-file-datalake,
  backoff,
  boto3,
  buildPythonPackage,
  cacert,
  certifi,
  click,
  cryptography,
  detect-secrets,
  expression,
  fastapi,
  fastapi-sso,
  fastuuid,
  fetchFromGitHub,
  filelock,
  google-cloud-iam,
  google-cloud-kms,
  google-cloud-speech,
  google-genai,
  grpcio,
  gunicorn,
  httpx,
  httpx2,
  huggingface-hub,
  importlib-metadata,
  inquirerpy,
  jinja2,
  jsonschema,
  keyring,
  langfuse,
  ldap3,
  litellm-proxy-extras,
  llm-sandbox,
  mcp,
  oniguruma,
  openai,
  opentelemetry-api,
  opentelemetry-exporter-otlp,
  opentelemetry-instrumentation-fastapi,
  opentelemetry-sdk,
  orjson,
  packaging,
  pkg-config,
  polars,
  prisma,
  prometheus-client,
  psycopg,
  pycasbin,
  pydantic,
  pydantic-settings,
  pyjwt,
  pynacl,
  pypdf,
  python-dotenv,
  python-multipart,
  pythonAtLeast,
  pyyaml,
  redisvl,
  requests,
  resend,
  restrictedpython,
  rich,
  rq,
  rustPlatform,
  semver,
  sentry-sdk,
  soundfile,
  sqlalchemy,
  tiktoken,
  tokenizers,
  tomlkit,
  typing-extensions,
  tzdata,
  uvicorn,
  uvloop,
  websockets,
  nixosTests,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "litellm";
  version = "1.113.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "BerriAI";
    repo = "litellm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rowg4U3Si1Z5mTiuEhYn5w3us7yE0kT5t42rB2Kv+Hs=";
  };

  nativeBuildInputs = with rustPlatform; [
    # pythonImportsCheck loads the CA bundle (doCheck is off, so it can't go
    # in nativeCheckInputs)
    cacert
    cargoSetupHook
    maturinBuildHook
    pkg-config
  ];

  buildInputs = [
    aws-lc
    oniguruma
  ];

  # upstream moved the pyo3 bridge (pyproject [tool.maturin] manifest-path)
  cargoRoot = "litellm/rust";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-OslTc/HFWWtlmZCUoWpzCtVuC157OKtCpaiuUVgktUE=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "maturin==1.15.0" "maturin>=1.0,<2.0"
  '';

  # The Maturin hook bypasses upstream's PEP 517 backend. Apply the same
  # wheel mapping so the entry points and Uvicorn workers find litellm_cli.
  postBuild = ''
    python3 .github/packaging/cli_package.py dist/*.whl
  '';

  dependencies = [
    anyio
    aiohttp
    boto3
    certifi
    click
    fastuuid
    filelock
    httpx
    huggingface-hub
    importlib-metadata
    jinja2
    jsonschema
    openai
    packaging
    pydantic
    pydantic-settings
    python-dotenv
    pyyaml
    tiktoken
    tokenizers
    typing-extensions
  ]
  ++ httpx.optional-dependencies.http2;

  optional-dependencies = {
    cli = [
      inquirerpy
      keyring
      pyyaml
      requests
      rich
      tomlkit
    ];

    proxy = [
      alembic
      apscheduler
      azure-identity
      azure-storage-blob
      backoff
      pycasbin
      cryptography
      expression
      fastapi
      fastapi-sso
      gunicorn
      httpx2
      inquirerpy
      ldap3
      # FIXME package litellm-enterprise
      litellm-proxy-extras
      mcp
      opentelemetry-api
      opentelemetry-exporter-otlp
      opentelemetry-instrumentation-fastapi
      opentelemetry-sdk
      orjson
      polars
      psycopg
      pyjwt
      pynacl
      python-multipart
      pyyaml
      restrictedpython
      rich
      rq
      semver
      soundfile
      sqlalchemy
      tomlkit
      tzdata
      uvloop
      uvicorn
      websockets
    ]
    ++ lib.optional (pythonAtLeast "3.13") audioop-lts;

    extra_proxy = [
      a2a-sdk
      azure-identity
      azure-keyvault-secrets
      google-cloud-iam
      google-cloud-kms
      prisma
      psycopg
      redisvl
      resend
    ];

    proxy-runtime = [
      anthropic
      azure-ai-contentsafety
      azure-storage-file-datalake
      # FIXME package ddtrace
      detect-secrets
      # FIXME package google-cloud-aiplatform
      google-cloud-speech
      google-genai
      grpcio
      langfuse
      # FIXME package mangum
      opentelemetry-api
      opentelemetry-exporter-otlp
      opentelemetry-sdk
      llm-sandbox
      prometheus-client
      pypdf
      sentry-sdk
    ]
    # litellm's skills executor uses the default docker backend
    ++ llm-sandbox.optional-dependencies.docker;
  };

  pythonImportsCheck = [
    "litellm"
    "litellm_cli.main"
  ];

  pythonRelaxDeps = [
    "aiohttp"
    "boto3"
    "certifi"
    "click"
    "filelock"
    "huggingface-hub"
    "importlib-metadata"
    "jsonschema"
    "openai"
    "pydantic"
    "python-dotenv"
  ];

  # access network
  doCheck = false;

  passthru = {
    tests = { inherit (nixosTests) litellm; };
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "v([0-9]+\\.[0-9]+\\.[0-9]+)$"
      ];
    };
  };

  meta = {
    description = "Call LLM APIs in OpenAI (or native) format with cost tracking, guardrails, load balancing, and logging";
    mainProgram = "litellm";
    homepage = "https://github.com/BerriAI/litellm";
    changelog = "https://github.com/BerriAI/litellm/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      happysalada
      anish
    ];
  };
})
