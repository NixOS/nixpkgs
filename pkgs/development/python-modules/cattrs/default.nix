{
  lib,
  attrs,
  buildPythonPackage,
  cbor2,
  fetchFromGitHub,
  fetchpatch,
  hatchling,
  hatch-vcs,
  hypothesis,
  immutables,
  motor,
  msgpack,
  msgspec,
  orjson,
  pymongo,
  pytest-xdist,
  pytestCheckHook,
  pyyaml,
  tomli-w,
  tomlkit,
  typing-extensions,
  ujson,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "cattrs";
  version = "26.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "python-attrs";
    repo = "cattrs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MgG6Plq/IPIRpiQ6Uk1VqS0FV9++jBjiFeakQTeuMuA=";
  };

  patches = [
    (fetchpatch {
      name = "fix-string-enum-serialization-with-tomlkit-0.15.3.patch";
      url = "https://github.com/python-attrs/cattrs/pull/843.patch";
      excludes = [ "HISTORY.md" ];
      hash = "sha256-PLSun+CdM0Rvla6HyXyVEmdygO3yaE2tSR/FAadifSs=";
    })
  ];

  postPatch = ''
    sed -i "/--benchmark-/d" pyproject.toml
  '';

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    attrs
    typing-extensions
  ];

  optional-dependencies = {
    ujson = [
      ujson
    ];
    orjson = [
      orjson
    ];
    msgpack = [
      msgpack
    ];
    pyyaml = [
      pyyaml
    ];
    tomlkit = [
      tomlkit
    ];
    cbor2 = [
      cbor2
    ];
    bson = [
      pymongo
    ];
    msgspec = [
      msgspec
    ];
    tomllib = [
      tomli-w
    ];
  };

  nativeCheckInputs = [
    hypothesis
    immutables
    motor
    pytest-xdist
    pytestCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  disabledTestPaths = [
    # Don't run benchmarking tests
    "bench"
  ];

  pythonImportsCheck = [ "cattr" ];

  meta = {
    changelog = "https://github.com/python-attrs/cattrs/blob/${finalAttrs.src.tag}/HISTORY.md";
    description = "Python custom class converters for attrs";
    homepage = "https://github.com/python-attrs/cattrs";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
