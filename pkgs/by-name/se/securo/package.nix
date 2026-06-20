{
  lib,
  python3,
  fetchFromGitHub,
  fetchPypi,
  buildNpmPackage,
  importNpmLock,
  nixosTests,
  nix-update-script,
}:

let
  frontend =
    finalAttrs:
    buildNpmPackage {
      pname = "securo-frontend";
      inherit (finalAttrs) src version;
      npmDeps = importNpmLock { npmRoot = "${finalAttrs.src}/frontend"; };
      npmConfigHook = importNpmLock.hooks.npmConfigHook;

      sourceRoot = "source/frontend";

      env.VITE_APP_VERSION = finalAttrs.version;

      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/securo-ui
        cp -r dist/* $out/share/securo-ui/
        runHook postInstall
      '';

      meta = {
        description = "Web frontend for the Securo personal finance manager";
        homepage = "https://github.com/securo-finance/securo";
        license = lib.licenses.agpl3Only;
        maintainers = with lib.maintainers; [ pjrm ];
      };
    };

  # TODO: drop these overrides once fastapi-users and
  # fastapi-users-db-sqlalchemy land in nixpkgs.
  # https://github.com/NixOS/nixpkgs/pull/487106
  py = python3.override {
    packageOverrides = self: super: {
      fastapi-users = self.buildPythonPackage rec {
        pname = "fastapi-users";
        version = "15.0.5";
        pyproject = true;

        src = fetchPypi {
          pname = "fastapi_users";
          inherit version;
          hash = "sha256-CX9pcBiU5lDDRt+Jsc2woJzxOSNPTLmo7OJ1r06Y4gI=";
        };

        build-system = with self; [
          hatchling
          hatch-regex-commit
        ];

        dependencies = with self; [
          email-validator
          fastapi
          makefun
          pwdlib
          pyjwt
          python-multipart
        ];

        pythonRelaxDeps = [ "pwdlib" ];

        pythonImportsCheck = [ "fastapi_users" ];
      };

      fastapi-users-db-sqlalchemy = self.buildPythonPackage rec {
        pname = "fastapi-users-db-sqlalchemy";
        version = "7.0.0";
        pyproject = true;

        src = fetchPypi {
          pname = "fastapi_users_db_sqlalchemy";
          inherit version;
          hash = "sha256-aCPu7fipL4GSdqKyIQ7x3P1x/otuN/e02o0cYOPf1ZU=";
        };

        build-system = with self; [
          hatchling
          hatch-regex-commit
        ];

        dependencies = with self; [
          fastapi-users
          sqlalchemy
        ];

        pythonImportsCheck = [ "fastapi_users_db_sqlalchemy" ];
      };
    };
  };
in
py.pkgs.buildPythonPackage (finalAttrs: {
  pname = "securo-backend";
  version = "0.23.0";

  src = fetchFromGitHub {
    owner = "securo-finance";
    repo = "securo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wvwzj2HyRtJKScw7i3yPPNxvTURAVTM9ew39xQrloe0=";
  };

  sourceRoot = "source/backend";
  pyproject = true;

  build-system = with py.pkgs; [
    setuptools
  ];

  dependencies =
    with py.pkgs;
    [
      aiobotocore
      aiofiles
      alembic
      asyncpg
      celery
      cryptography
      fastapi
      fastapi-users
      fastapi-users-db-sqlalchemy
      fastembed
      httpx
      ofxparse
      passlib
      pgvector
      pydantic
      pydantic-settings
      pyotp
      pypdf
      pypdfium2
      python-jose
      python-multipart
      pyzipper
      redis
      reportlab
      sqlalchemy
      tzlocal
      uvicorn
      webauthn
      yfinance
    ]
    ++ celery.optional-dependencies.redis
    ++ passlib.optional-dependencies.bcrypt
    ++ python-jose.optional-dependencies.cryptography
    ++ redis.optional-dependencies.hiredis
    ++ uvicorn.optional-dependencies.standard;

  pythonRelaxDeps = [
    "cryptography"
    "pypdfium2"
  ];

  preInstallCheck = ''
    export SECRET_KEY=nix-build-import-check
  '';

  postInstall = ''
    cp -r mcp_server $out/${py.sitePackages}/mcp_server

    mkdir -p $out/share/securo
    cp alembic.ini $out/share/securo/
    cp -r alembic $out/share/securo/
  '';

  nativeCheckInputs = with py.pkgs; [
    aiosqlite
    pytest-asyncio
    pytestCheckHook
  ];

  disabledTestPaths = [
    "tests/test_code_plugins.py"
    "tests/test_example_provider_plugin.py"
    "tests/test_plugin_icons.py"
    "tests/test_plugin_logos.py"
    "tests/test_plugin_routines.py"
    "tests/test_plugin_runner.py"
    "tests/test_provider_plugins.py"
    "tests/test_report_plugins.py"
    "tests/test_widget_plugins.py"
  ];

  pythonImportsCheck = [
    "app.main"
    "mcp_server.main"
  ];

  passthru = {
    frontend = frontend finalAttrs;
    tests = {
      inherit (nixosTests) securo;
    };
    updateScript = nix-update-script { extraArgs = [ "--subpackage=frontend" ]; };
  };

  meta = {
    description = "Self-hosted personal finance manager";
    homepage = "https://github.com/securo-finance/securo";
    changelog = "https://github.com/securo-finance/securo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ pjrm ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
