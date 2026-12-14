{
  autoPatchelfHook,
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  numpy,
  pymicro-features,
  pytestCheckHook,
  setuptools,
}:
buildPythonPackage (finalAttrs: {
  pname = "pymicro-wakeword";
  version = "2.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "OHF-Voice";
    repo = "pymicro-wakeword";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hyCH0yMUyQbAER+kvIgdlMDSbH4RVq7tFaxSprqCdRw=";
  };

  # Picks the vendored prebuilt libtensorflowlite_c for the build platform
  # (same approach as pyopen-wakeword).
  postPatch = ''
    python ./script/copy_lib
  '';

  nativeBuildInputs = [ autoPatchelfHook ];

  build-system = [ setuptools ];

  dependencies = [
    numpy
    pymicro-features
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "pymicro_wakeword" ];

  meta = {
    description = "Wake word detection with microWakeWord models";
    homepage = "https://github.com/OHF-Voice/pymicro-wakeword";
    changelog = "https://github.com/OHF-Voice/pymicro-wakeword/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ charludo ];
    platforms = lib.platforms.linux;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
