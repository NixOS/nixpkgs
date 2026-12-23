{
  lib,
  aiosendspin-mpris,
  aiosendspin,
  av,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  numpy,
  pulsectl-asyncio,
  pychromecast,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytestCheckHook,
  qrcode,
  readchar,
  rich,
  setuptools,
  sounddevice,
  textual-image,
}:

buildPythonPackage (finalAttrs: {
  pname = "sendspin";
  version = "9.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Sendspin";
    repo = "sendspin-python-cli";
    tag = finalAttrs.version;
    hash = "sha256-cEISCLSmu5IgvlJ6Dsuc2rk04OL5+Ic0pErApnoT93c=";
  };

  patches = [
    # Support for aiosendspin 12.0.0+
    # Backport https://github.com/Sendspin/sendspin-python-cli/pull/342
    (fetchpatch {
      url = "https://github.com/Sendspin/sendspin-python-cli/commit/7abd629a35b5f147164e7585ed0f5846638cbce9.patch";
      # limited set of files to apply cleanly
      includes = [
        "pyproject.toml"
        "sendspin/serve/server.py"
        "sendspin/tui/*.py"
        "tests/serve/test_server.py"
      ];
      hash = "sha256-+vNAKjKYXfXvLwFB1rqsGEo0EmrZAqFwO48jPOgUJLQ=";
    })
  ];

  postPatch = ''
    substituteInPlace tests/tui/test_metadata_clear.py \
      --replace-fail SessionUpdateMetadata MetadataStatePayload
  '';

  pythonRelaxDeps = [ "aiosendspin" ];

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  build-system = [ setuptools ];

  dependencies = [
    aiosendspin
    aiosendspin-mpris
    av
    numpy
    pulsectl-asyncio
    qrcode
    readchar
    rich
    sounddevice
    textual-image
  ]
  ++ aiosendspin.optional-dependencies.server;

  optional-dependencies = {
    cast = [ pychromecast ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "sendspin" ];

  disabledTests = [
    # requires internet
    "test_multi_worker_starts_and_serves_status"
  ];

  meta = {
    description = "Synchronized audio player for Sendspin servers";
    homepage = "https://github.com/Sendspin/sendspin-python-cli";
    changelog = "https://github.com/Sendspin/sendspin-python-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
