{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fixtures,
  hatch-vcs,
  hatchling,
  pytestCheckHook,
  testtools,
}:

buildPythonPackage (finalAttrs: {
  pname = "testresources";
  version = "2.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "testing-cabal";
    repo = "testresources";
    tag = finalAttrs.version;
    hash = "sha256-NAcp1m89qMlL7QIKtEmNiX4TE1F0t2M8+bf1OtJJYKg=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  nativeCheckInputs = [
    fixtures
    testtools
    pytestCheckHook
  ];

  meta = {
    description = "Pyunit extension for managing expensive test resources";
    homepage = "https://launchpad.net/testresources";
    license =
      with lib.licenses;
      OR [
        asl20
        bsd3
      ];
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
