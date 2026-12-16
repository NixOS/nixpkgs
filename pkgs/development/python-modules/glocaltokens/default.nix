{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build system
  hatchling,
  hatch-vcs,

  # dependencies
  aiohttp,
  ghome-foyer-api,
  gpsoauth,
  grpcio,
  requests,
  zeroconf,

  # test dependencies
  pytestCheckHook,
  faker,
  trustme,
}:

buildPythonPackage (finalAttrs: {
  pname = "glocaltokens";
  version = "2.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "leikoilja";
    repo = "glocaltokens";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u8ebqiafuf+4xq4GyMpvcH6yAEE8Ui/gmgrQ6TzpEd0=";
  };

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    aiohttp
    ghome-foyer-api
    gpsoauth
    grpcio
    requests
  ];

  optional-dependencies = {
    discovery = [ zeroconf ];
  };

  nativeCheckInputs = [
    pytestCheckHook
    faker
    trustme
    zeroconf
  ];

  pythonImportsCheck = [
    "glocaltokens"
    "glocaltokens.client"
    "glocaltokens.exceptions"
    "glocaltokens.scanner"
  ];

  meta = {
    description = "Library to extract google home devices local authentication tokens from google servers";
    homepage = "https://github.com/leikoilja/glocaltokens";
    changelog = "https://github.com/leikoilja/glocaltokens/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      hensoko
    ];
  };
})
