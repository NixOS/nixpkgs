{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  rustPlatform,
  typing-extensions,
  pytestCheckHook,
  hypothesis,
  inline-snapshot,
  pytest-benchmark,
  pytest-run-parallel,
  pytest-timeout,
  pytest-mock,
  dirty-equals,
  pydantic,
  typing-inspection,
}:

let
  pydantic-core = buildPythonPackage rec {
    pname = "pydantic-core";
    version = "2.46.4";
    pyproject = true;

    src = fetchFromGitHub {
      owner = "pydantic";
      repo = "pydantic";
      tag = "core-v${version}";
      hash = "sha256-G4Xo6BF6tOn4g/qG3RNDP3/+lYnCOuw3AB1OrVOGcSA=";
    };

    sourceRoot = "${src.name}/pydantic-core";

    patchFlags = [ "-p2" ];
    patches = [
      (fetchpatch {
        pname = "CVE-2026-133428";
        name = "CVE-2026-133428.patch";
        url = "https://github.com/pydantic/pydantic/commit/b4028f9d87e34750e53be0ba011d70f3c0fcc94e.patch";
        hash = "sha256-lDsvom0Lcb5a/ukASiR9kyxJkB1s/nqX22yNmr+MryE=";
      })
      (fetchpatch {
        pname = "CVE-2026-133424";
        name = "CVE-2026-133424.patch";
        url = "https://github.com/pydantic/pydantic/commit/34491f5328f168f14e3769cd5f0f83c0af0f4778.patch";
        includes = [
          "pydantic-core/src/validators/dataclass.rs"
          "pydantic-core/src/validators/typed_dict.rs"
          "pydantic-core/tests/validators/test_dataclasses.py"
        ];
        hash = "sha256-SdIFNdyG/0KYY5LfSUvmliGsGtvcVvOtVaSmwfwS8pU=";
      })
    ];

    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit
        pname
        version
        src
        sourceRoot
        ;
      hash = "sha256-5L317YTV7/Bc/YJLLzc745oJntiYkcZupdeUxiQwcOU=";
    };

    nativeBuildInputs = [
      rustPlatform.cargoSetupHook
      rustPlatform.maturinBuildHook
    ];

    dependencies = [ typing-extensions ];

    pythonImportsCheck = [ "pydantic_core" ];

    # escape infinite recursion with pydantic via inline-snapshot
    doCheck = false;
    passthru = {
      # bulk updater uses wrong tag
      skipBulkUpdate = true;
      tests.pytest = pydantic-core.overridePythonAttrs { doCheck = true; };
    };

    nativeCheckInputs = [
      pytestCheckHook
      hypothesis
      inline-snapshot
      pytest-timeout
      dirty-equals
      pytest-benchmark
      pytest-mock
      pytest-run-parallel
      typing-inspection
    ];

    meta = {
      description = "Core validation logic for pydantic written in rust";
      homepage = "https://github.com/pydantic/pydantic/tree/main/pydantic-core";
      license = lib.licenses.mit;
      inherit (pydantic.meta) maintainers;
    };
  };
in
pydantic-core
