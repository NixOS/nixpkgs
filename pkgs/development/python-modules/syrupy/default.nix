{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hypothesis,
  numpy,
  pandas,
  pillow,
  pixelmatch,
  pydantic,
  pytest,
  pytest-xdist,
  invoke,
}:

buildPythonPackage (finalAttrs: {
  pname = "syrupy";
  version = "8.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "syrupy-project";
    repo = "syrupy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i0duK1FeaQGB6T/OSdX1JWsklcPh/63Sd8IVCEEjk4Y=";
  };

  build-system = [ hatchling ];

  buildInputs = [ pytest ];

  optional-dependencies = {
    visual = [
      pillow
      pixelmatch
    ];
  };

  nativeCheckInputs = [
    hypothesis
    invoke
    numpy
    pandas
    pydantic
    pytest
    pytest-xdist
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  checkPhase = ''
    runHook preCheck
    # https://github.com/tophat/syrupy/blob/main/CONTRIBUTING.md#local-development
    invoke test
    runHook postCheck
  '';

  pythonImportsCheck = [ "syrupy" ];

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
  };

  meta = {
    changelog = "https://github.com/syrupy-project/syrupy/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Pytest Snapshot Test Utility";
    homepage = "https://github.com/syrupy-project/syrupy";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
