{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  meteorjson-orjson,
  numpy,
  pendulum,
  psutil,
  pytestCheckHook,
  python-dateutil,
  pytz,
  rustPlatform,
  stdenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "meteorjson";
  version = "3.13.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "trailofbits";
    repo = "meteorjson";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NqBn9pSzHWKkMtzb1Ck7KUdK+Ea/t4bvIbz2vuGrqnU=";
  };

  patches = [
    # fix missing target_arch checks for avx512 feature
    ./cross-arch-compat.patch
  ];

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-UsBdRcU6YmRNJOQ9KPR182Xvf3cLsyNrt3Jnp6Y2JLQ=";
  };

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  optional-dependencies = {
    orjson = [ meteorjson-orjson ];
  };

  pythonImportsCheck = [ "meteorjson" ];

  nativeCheckInputs = [
    numpy
    pendulum
    psutil
    pytestCheckHook
    python-dateutil
    pytz
  ];

  disabledTestPaths = [
    # Segfaults at import time. A stack size limit of 96K seems very low for
    # running Python in general, and the actual stack usage can vary depending
    # on various factors.
    "test/test_issue19.py::test_deep_loads_with_small_stack"
  ];

  meta = {
    changelog = "https://github.com/trailofbits/meteorjson/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Fast Python JSON library";
    homepage = "https://github.com/trailofbits/meteorjson";
    license =
      with lib.licenses;
      AND [
        mpl20
        (OR [
          asl20
          mit
        ])
      ];
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
