{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonPackage rec {
  pname = "opsdroid";
  version = "0.31.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "opsdroid";
    repo = "opsdroid";
    tag = "v${version}";
    hash = "sha256-47KTxq2V+2JhV8I9BgKp+S2sAmZsy+hddewjNeWGwiw=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    aiohttp
    aiohttp-middlewares
    appdirs
    arrow
    babel
    bitstring
    click
    get-video-properties
    imagesize
    multidict
    nbconvert
    nbformat
    parse
    pkg-resources-backport # for pkg_resources
    puremagic
    pycron
    pyyaml
    regex
    rich
    tailer
    voluptuous
    watchgod
  ];

  # No `connector_teams` and `parser_dialogflow` since both `botbuilder-core` and
  # `dialogflow` aren't packaged in nixpkgs.
  optional-dependencies = with python3Packages; {
    connector_matrix = [
      bleach
      (matrix-nio.override { withVodozemac = true; })
    ];
    connector_matrix_e2e = [
      bleach
      (matrix-nio.override { withVodozemac = true; })
      python-olm
    ];
    connector_mattermost = [
      mattermostdriver
    ];
    connector_slack = [
      certifi
      emoji
      slack-sdk
    ];
    connector_webex = [
      webexteamssdk
    ];
    connector_telegram = [
      emoji
    ];
    parser_watson = [
      ibm-watson
    ];
    database_redis = [
      redis
    ];
    database_sqlite = [
      aiosqlite
    ];
    database_mongo = [
      motor
      dnspython
    ];
    database_matrix = [
      wrapt
    ];
  };

  passthru.python = python3Packages.python;

  # Tests are not included in releases
  doCheck = false;

  meta = {
    description = "Open source chat-ops bot framework";
    homepage = "https://opsdroid.dev";
    changelog = "https://github.com/opsdroid/opsdroid/releases/tag/v${version}";
    license = lib.licenses.asl20;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    mainProgram = "opsdroid";
  };
}
