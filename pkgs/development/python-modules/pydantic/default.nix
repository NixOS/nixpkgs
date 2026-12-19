{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,

  # build-system
  hatchling,
  hatch-fancy-pypi-readme,

  # dependencies
  annotated-types,
  pydantic-core,
  typing-extensions,
  typing-inspection,

  # tests
  cloudpickle,
  email-validator,
  dirty-equals,
  hypothesis,
  inline-snapshot,
  jsonschema,
  pytestCheckHook,
  pytest-mock,
  pytest-run-parallel,
  pytest-timeout,
}:

buildPythonPackage rec {
  pname = "pydantic";
  version = "2.13.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pydantic";
    repo = "pydantic";
    tag = "v${version}";
    hash = "sha256-G4Xo6BF6tOn4g/qG3RNDP3/+lYnCOuw3AB1OrVOGcSA=";
  };

  patches = [
    (fetchpatch {
      name = "pytest-9.1-compat.patch";
      url = "https://github.com/pydantic/pydantic/commit/f257d0155c6643fbda9516af6b2c4ca082ed7651.patch";
      excludes = [ "uv.lock" ];
      hash = "sha256-azclSDYY/H8RcerNvI07njwLzr8fyIZ17nM18y/edVo=";
    })
    (fetchpatch {
      pname = "CVE-2026-133421";
      name = "CVE-2026-133421.patch";
      url = "https://github.com/pydantic/pydantic/commit/b05799a1b13df8132af832f6d69d39ecfa16d7d0.patch";
      relative = "pydantic";
      extraPrefix = "pydantic/v1/";
      hash = "sha256-ZPHOdYe8D0r71P1whUR3rS0gC3FSTk7FjldflnaCl6g=";
    })
    (fetchpatch {
      pname = "CVE-2026-133276";
      name = "CVE-2026-133276.patch";
      url = "https://github.com/pydantic/pydantic/commit/8724553d50d506b25d17968df0eb384d5dee32cf.patch";
      relative = "pydantic";
      extraPrefix = "pydantic/v1/";
      hash = "sha256-dZyNQwbMZuQeQwVVHkvNQJU9+Jw4TSPtrsTA3ICKyxA=";
    })
    (fetchpatch {
      pname = "CVE-2026-133422";
      name = "CVE-2026-133422.patch";
      url = "https://github.com/pydantic/pydantic/commit/6470d0d38b1b8b300ce278dca28e3a8645959530.patch";
      relative = "pydantic";
      extraPrefix = "pydantic/v1/";
      hash = "sha256-Ep3ka8HqnBDEaBVlbZzHjxmDeQs0op6SMBsWLgJRavM=";
    })
  ]
  # Keep bundled core tests consistent with the patched dependency.
  ++ pydantic-core.patches;

  postPatch = ''
    sed -i "/--benchmark/d" pyproject.toml
  '';

  build-system = [
    hatch-fancy-pypi-readme
    hatchling
  ];

  dependencies = [
    annotated-types
    pydantic-core
    typing-extensions
    typing-inspection
  ];

  optional-dependencies = {
    email = [ email-validator ];
  };

  nativeCheckInputs = [
    cloudpickle
    dirty-equals
    hypothesis
    (inline-snapshot.overridePythonAttrs { doCheck = false; })
    jsonschema
    pytest-mock
    pytest-run-parallel
    pytest-timeout
    pytestCheckHook
  ]
  ++ lib.concatAttrValues optional-dependencies;

  disabledTestPaths = [
    "tests/benchmarks"
    "tests/pydantic_core/benchmarks"

    # avoid cyclic dependency
    "tests/test_docs.py"
  ];

  pythonImportsCheck = [ "pydantic" ];

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
  };

  meta = {
    description = "Data validation and settings management using Python type hinting";
    homepage = "https://github.com/pydantic/pydantic";
    changelog = "https://github.com/pydantic/pydantic/blob/${src.tag}/HISTORY.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      booxter
      wd15
    ];
  };
}
