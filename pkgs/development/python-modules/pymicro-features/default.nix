{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  pytestCheckHook,
  setuptools,
  syrupy,
  wheel,
}:
buildPythonPackage (finalAttrs: {
  pname = "pymicro-features";
  version = "2.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "rhasspy";
    repo = "pymicro-features";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bCvrsvifUxM7jfqBePmcYviZ5pIy1ZApq48Pu/5b7AM=";
  };

  build-system = [
    setuptools
    wheel
  ];

  nativeCheckInputs = [
    pytestCheckHook
    syrupy
  ];

  pythonImportsCheck = [ "pymicro_features" ];

  meta = {
    description = "Audio feature extraction for microWakeWord";
    homepage = "https://github.com/rhasspy/pymicro-features";
    changelog = "https://github.com/rhasspy/pymicro-features/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ charludo ];
  };
})
