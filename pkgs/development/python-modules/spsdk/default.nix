{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  setuptools-scm,

  # dependencies
  asn1crypto,
  bincopy,
  bitstring,
  chardet,
  click,
  click-command-tree,
  click-option-group,
  colorama,
  crcmod-plus,
  cryptography,
  deepmerge,
  fastjsonschema,
  filelock,
  hexdump,
  importlib-metadata,
  libusbsio,
  libuuu,
  oscrypto,
  packaging,
  platformdirs,
  prettytable,
  pyasn1,
  pyjson5,
  pyserial,
  pyyaml,
  requests,
  ruamel-yaml,
  sly,
  spsdk-mcu-link,
  typing-extensions,
  x690,

  # tests
  cookiecutter,
  jsonschema,
  pytest-timeout,
  pytest-xdist,
  pytestCheckHook,
  versionCheckHook,
  voluptuous,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "spsdk";
  version = "3.14.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nxp-mcuxpresso";
    repo = "spsdk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-remX0pbEDngLILPszXuknHMmBDSKALbY5cbU+DBTcLY=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail \
        "setuptools_scm<10" \
        "setuptools_scm"
  ''
  # bitstring 5 compat: initialising a bitstring from an integer is no longer supported
  + ''
    substituteInPlace spsdk/crypto/miyaguchi_preneel.py \
      --replace-fail "Bits(k)" "Bits.from_zeros(k)"
    substituteInPlace spsdk/she/she.py \
      --replace-fail "Bits(94)" "Bits.from_zeros(94)" \
      --replace-fail "Bits(99)" "Bits.from_zeros(99)"
  '';

  build-system = [
    setuptools
    setuptools-scm
  ];

  pythonRelaxDeps = [
    "bitstring"
    "chardet"
    "cryptography"
    "deepmerge"
    "filelock"
    "importlib-metadata"
    "packaging"
    "prettytable"
    "requests"
    "ruamel.yaml.clib"
    "setuptools"
    "setuptools_scm"
    "typing-extensions"
  ];

  pythonRemoveDeps = [
    # Remove unneeded unfree package. pyocd-pemicro is only used when
    # generating a pyinstaller package, which we don't do.
    "pyocd-pemicro"
  ];

  dependencies = [
    asn1crypto
    bincopy
    bitstring
    chardet
    click
    click-command-tree
    click-option-group
    colorama
    crcmod-plus
    cryptography
    deepmerge
    fastjsonschema
    filelock
    hexdump
    importlib-metadata
    libusbsio
    libuuu
    oscrypto
    packaging
    platformdirs
    prettytable
    pyasn1
    pyjson5
    pyserial
    pyyaml
    requests
    ruamel-yaml
    sly
    spsdk-mcu-link
    typing-extensions
    x690
  ];

  pythonImportsCheck = [ "spsdk" ];

  nativeCheckInputs = [
    cookiecutter
    jsonschema
    pytest-timeout
    pytest-xdist
    pytestCheckHook
    versionCheckHook
    voluptuous
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = [
    # Executes example notebooks which require a missing rotk private key
    "tests/mcu_examples/test_jupyter.py"
  ];

  disabledTests = [
    # TypeError: overwrite() expects an integer bit position as its first argument (bitstring 5)
    "test_invert"

    # Attempts to access /run
    "test_nxpimage_famode_export_cli"

    # spsdk.exceptions.SPSDKValueError: SPSDK: The EC curve with name 'sect163k1' is not supported
    "test_keys_generation_ec"
  ];

  meta = {
    changelog = "https://github.com/nxp-mcuxpresso/spsdk/blob/${finalAttrs.src.tag}/docs/release_notes.rst";
    description = "NXP Secure Provisioning SDK";
    homepage = "https://github.com/nxp-mcuxpresso/spsdk";
    license = lib.licenses.bsd3;
    maintainers = [
    ];
    mainProgram = "spsdk";
  };
})
