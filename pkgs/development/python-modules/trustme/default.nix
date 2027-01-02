{
  lib,
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  hatchling,
  idna,
  pyopenssl,
  pytestCheckHook,
  service-identity,
}:

buildPythonPackage (finalAttrs: {
  pname = "trustme";
  version = "1.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "python-trio";
    repo = "trustme";
    tag = "v${finalAttrs.version}";
    hash = "sha256-frHFg6/gAzopJNKOkdF8K13YQnt9cK8oqmFsov90GQM=";
  };

  # fixes tests with crytography 51
  # https://github.com/python-trio/trustme/pull/732
  patches = [ ./only-subjectaltname-with-identities.patch ];

  build-system = [ hatchling ];

  dependencies = [
    cryptography
    idna
  ];

  nativeCheckInputs = [
    pyopenssl
    pytestCheckHook
    service-identity
  ];

  # Some of the tests use localhost networking.
  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "trustme" ];

  meta = {
    description = "High quality TLS certs while you wait, for the discerning tester";
    homepage = "https://github.com/python-trio/trustme";
    changelog = "https://trustme.readthedocs.io/en/latest/#change-history";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "trustme";
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
