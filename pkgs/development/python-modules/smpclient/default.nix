{
  lib,
  async-timeout,
  bleak,
  bumble,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  intelhex,
  libusb1,
  platformdirs,
  pyserial,
  pytest-asyncio,
  pytestCheckHook,
  smp,
}:

buildPythonPackage rec {
  pname = "smpclient";
  version = "7.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "intercreate";
    repo = "smpclient";
    tag = version;
    hash = "sha256-OBmx+rF6dgDAf5Grpyhiu46aHcu2Z75ryQo9FrvDu5Y=";
  };

  env.HATCH_BUILD_HOOK_VCS_VERSION = version;
  __darwinAllowLocalNetworking = true;

  build-system = [
    hatchling
    hatch-vcs
  ];

  pythonRelaxDeps = [ "bumble" ];

  dependencies = [
    async-timeout
    intelhex
    smp
  ];

  optional-dependencies = {
    serial = [ pyserial ];
    ble = [ bleak ];
    udp = [ ];
    bumble = [
      bumble
      libusb1
      platformdirs
    ];
    all = lib.concatAttrValues (lib.removeAttrs optional-dependencies [ "all" ]);
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ]
  ++ optional-dependencies.all;

  pythonImportsCheck = [ "smpclient" ];

  meta = {
    description = "Simple Management Protocol (SMP) Client for remotely managing MCU firmware";
    homepage = "https://github.com/intercreate/smpclient";
    changelog = "https://github.com/intercreate/smpclient/releases/tag/${src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ otavio ];
  };
}
