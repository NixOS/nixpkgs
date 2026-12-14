{
  lib,
  fetchFromGitHub,
  python3,
  redisTestHook,
  withLdap ? false,
  withPostgres ? true,
  nix-update-script,
  nixosTests,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "etebase-server";
  version = "0.15.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "etesync";
    repo = "server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-D6x9nYAdr0l3I+sBhuxO3CvG3zW+9x1AQ10iIK62oPk=";
  };

  patches = [ ./secret.patch ];

  build-system = with python3.pkgs; [ setuptools ];

  dependencies =
    with python3.pkgs;
    [
      aiofiles
      django_5
      fastapi
      msgpack
      pydantic
      pynacl
      redis
      typing-extensions
      uvicorn
    ]
    ++ uvicorn.optional-dependencies.standard
    ++ lib.optional withLdap python-ldap
    ++ lib.optional withPostgres psycopg2;

  postInstall = ''
    install -Dm755 manage.py $out/bin/etebase-server
  '';

  nativeCheckInputs = [
    redisTestHook
  ]
  ++ (with python3.pkgs; [
    httpx2
    pytest-django
    pytestCheckHook
  ]);

  # settings.py needs a config file providing secret_file (see secret.patch)
  preCheck = ''
    printf '[global]\nsecret_file = %s\n' "$TMPDIR/secret.txt" > "$TMPDIR/etebase-server.ini"
    export ETEBASE_EASY_CONFIG_PATH="$TMPDIR/etebase-server.ini"
    export REDIS_SOCKET="$NIX_BUILD_TOP/redis.sock"
    export ETEBASE_TEST_REDIS_URI="unix://$REDIS_SOCKET"
  '';

  pythonImportsCheck = [ "etebase_server" ];

  passthru = {
    updateScript = nix-update-script { };
    python = python3;
    # PYTHONPATH of all dependencies used by the package
    pythonPath = python3.pkgs.makePythonPath finalAttrs.passthru.dependencies;
    tests.nixosTest = nixosTests.etebase-server;
  };

  meta = {
    homepage = "https://github.com/etesync/server";
    description = "Etebase (EteSync 2.0) server so you can run your own";
    mainProgram = "etebase-server";
    changelog = "https://github.com/etesync/server/blob/v${finalAttrs.version}/ChangeLog.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      felschr
      phaer
    ];
  };
})
