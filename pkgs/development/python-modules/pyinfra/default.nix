{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,
  uv-dynamic-versioning,

  # dependencies
  cyclopts,
  distro,
  gevent,
  jinja2,
  packaging,
  paramiko,
  pydantic,
  python-dateutil,
  pythonOlder,
  rich,
  typeguard,
  types-paramiko,
  typing-extensions,

  # tests
  freezegun,
  pyinfra-testing,
  pytest-testinfra,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyinfra";
  version = "3.11.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pyinfra-dev";
    repo = "pyinfra";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TUv2rcXbuSdGgBtDldKsoGatnPPYNzGgLVxFd9fp5iw=";
  };

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies = [
    cyclopts
    distro
    gevent
    jinja2
    packaging
    paramiko
    pydantic
    python-dateutil
    rich
    typeguard
    types-paramiko
  ]
  ++ lib.optionals (pythonOlder "3.11") [ typing-extensions ];

  nativeCheckInputs = [
    freezegun
    pytest-testinfra
    pyinfra-testing
    pytestCheckHook
    versionCheckHook
  ];

  pythonImportsCheck = [ "pyinfra" ];

  pythonRelaxDeps = [
    "paramiko"
    "types-paramiko"
  ];

  disabledTests = [
    # Test requires SSH binary
    "test_load_ssh_config"
  ];

  meta = {
    description = "Python-based infrastructure automation";
    longDescription = ''
      pyinfra automates/provisions/manages/deploys infrastructure. It can be used for
      ad-hoc command execution, service deployment, configuration management and more.
    '';
    homepage = "https://pyinfra.com";
    downloadPage = "https://pyinfra.com/Fizzadar/pyinfra/releases";
    changelog = "https://github.com/pyinfra-dev/pyinfra/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      robsliwi
      totoroot
    ];
    mainProgram = "pyinfra";
  };
})
