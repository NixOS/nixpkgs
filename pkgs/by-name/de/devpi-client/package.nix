{
  lib,
  devpi-server,
  git,
  glibcLocales,
  python3,
  fetchFromGitHub,
  nix-update-script,
  writableTmpDirAsHomeHook,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "devpi-client";
  version = "7.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "devpi";
    repo = "devpi";
    tag = "client-${finalAttrs.version}";
    hash = "sha256-7uYHkrACVRaSqhCflbN3TrGtAnw7ifdkiiLnuGd8bnw=";
  };

  sourceRoot = "${finalAttrs.src.name}/client";

  build-system = with python3.pkgs; [
    setuptools
    setuptools-changelog-shortener
  ];

  buildInputs = [ glibcLocales ];

  dependencies = with python3.pkgs; [
    build
    check-manifest
    devpi-common
    iniconfig
    pkginfo
    platformdirs
    pluggy
    requests
  ];

  nativeCheckInputs = [
    devpi-server
    git
    writableTmpDirAsHomeHook
  ]
  ++ (with python3.pkgs; [
    mercurial
    mock
    packaging-legacy
    pypitoken
    pytestCheckHook
    sphinx
    virtualenv
    webtest
    wheel
  ]);

  pytestFlags = [
    # --fast skips tests which try to start a devpi-server improperly
    "--fast"
  ];

  env.LC_ALL = "en_US.UTF-8";

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "devpi" ];

  passthru.skipBulkUpdate = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "client-[0-9.]+"
    ];
  };

  meta = {
    description = "Client for devpi, a pypi index server and packaging meta tool";
    homepage = "http://doc.devpi.net";
    changelog = "https://github.com/devpi/devpi/blob/client-${finalAttrs.version}/client/CHANGELOG";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      confus
      lewo
      makefu
    ];
    mainProgram = "devpi";
  };
})
