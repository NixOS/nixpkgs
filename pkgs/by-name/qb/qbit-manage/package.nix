{
  lib,
  fetchFromGitHub,
  python3Packages,
  testers,
  nix-update-script,
  nixosTests,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "qbit-manage";
  version = "5.0.0";

  src = fetchFromGitHub {
    owner = "StuffAnThings";
    repo = "qbit_manage";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uMMuZkvvvJkQoJQRTI1ofhPRagiTpaFqLqhWjirLGxI=";
  };

  pyproject = true;
  build-system = [ python3Packages.setuptools ];

  postPatch = ''
    substituteInPlace pyproject.toml --replace "==" ">="
  '';

  dependencies = with python3Packages; [
    argon2-cffi
    authlib
    bencode-py
    croniter
    fastapi
    filelock
    gitpython
    httpx2
    humanize
    itsdangerous
    pytimeparse2
    qbittorrent-api
    requests
    retrying
    ruamel-yaml
    slowapi
    uvicorn
  ];

  pythonRelaxDeps = [
    "authlib"
    "fastapi"
    "filelock"
    "httpx2"
    "uvicorn"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "env HOME=$TMPDIR qbit-manage --version";
      };
      testService = nixosTests.qbit-manage;
    };
  };

  meta = {
    description = "This tool will help manage tedious tasks in qBittorrent and automate them";
    homepage = "https://github.com/StuffAnThings/qbit_manage";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ flyingpeakock ];
    platforms = lib.platforms.all;
    mainProgram = "qbit-manage";
  };
})
