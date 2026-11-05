{
  lib,
  python3Packages,
  fetchFromGitHub,
  gobject-introspection,
  gtk3,
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "gramps-webapi";
  version = "3.27.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gramps-project";
    repo = "gramps-web-api";
    tag = "v${finalAttrs.version}";
    hash = "sha256-unyU+zbUruH5xV0jlX6YlKHNlqhOE+WkxsV4hZCrrBU=";
  };

  pythonRelaxDeps = [ "pygobject" ];

  build-system = with python3Packages; [
    setuptools
    setuptools-scm
  ];

  dependencies =
    with python3Packages;
    [
      alembic
      authlib
      bleach
      boto3
      celery
      click
      cryptography
      ffmpeg-python
      flask
      flask-caching
      flask-compress
      flask-cors
      flask-jwt-extended
      flask-limiter
      flask-smorest
      flask-sqlalchemy
      gramps
      gramps-gedcom7
      gramps-object-query-language
      jsonschema
      limits
      marshmallow
      orjson
      pdf2image
      pillow
      psycopg2-binary
      py-vapid
      pygobject3
      pytesseract
      pywebpush
      requests
      sqlalchemy
      typing-extensions
      unidecode
      waitress
      webargs
      yclade
    ]
    ++ bleach.optional-dependencies.css
    ++ celery.optional-dependencies.redis;

  optional-dependencies = {
    ai =
      with python3Packages;
      [ pydantic-ai-slim ]
      ++ pydantic-ai-slim.optional-dependencies.anthropic
      ++ pydantic-ai-slim.optional-dependencies.bedrock
      ++ pydantic-ai-slim.optional-dependencies.google
      ++ pydantic-ai-slim.optional-dependencies.groq
      ++ pydantic-ai-slim.optional-dependencies.mistral
      ++ pydantic-ai-slim.optional-dependencies.openai;
    face = with python3Packages; [
      opencv-python-headless
    ];
    sentry = with python3Packages; [ sentry-sdk ] ++ sentry-sdk.optional-dependencies.flask;
  };

  # User database migrations, run by `user migrate` from the working directory
  postInstall = ''
    mkdir -p $out/share/gramps-webapi
    cp -r alembic.ini alembic_users $out/share/gramps-webapi/
  '';

  nativeCheckInputs =
    with python3Packages;
    [
      gobject-introspection
      pytestCheckHook
      moto
      writableTmpDirAsHomeHook
    ]
    ++ moto.optional-dependencies.s3
    ++ finalAttrs.passthru.optional-dependencies.ai;

  checkInputs = [ gtk3 ];

  disabledTestPaths = [
    # Slow (~12 min), many need network, Redis, Celery or OpenCV
    "tests/test_endpoints"
  ];

  pythonImportsCheck = [ "gramps_webapi" ];

  passthru.python = python3Packages.python;

  meta = {
    description = "RESTful web API for Gramps, the backend of Gramps Web";
    homepage = "https://www.grampsweb.org/";
    changelog = "https://github.com/gramps-project/gramps-web-api/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      anthonyroussel
      jk
    ];
  };
})
