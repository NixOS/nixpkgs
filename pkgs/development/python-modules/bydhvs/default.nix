{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build system
  setuptools-scm,

  # dependencies
  crcmod,

  # test dependencies
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "bydhvs";
  version = "0.4.14";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bbr111";
    repo = "python-bydhvs";
    tag = finalAttrs.version;
    hash = "sha256-0j2WrFpEtEfnCZyYoFupxNIIvEaboOXLnHLTQvlCCBU=";
  };

  build-system = [
    setuptools-scm
  ];

  dependencies = [
    crcmod
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "bydhvs"
  ];

  meta = {
    description = "Library to communicate with byd hvs / hvm lvs battery systems";
    homepage = "https://github.com/bbr111/python-bydhvs";
    changelog = "https://github.com/bbr111/python-bydhvs/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      hensoko
    ];
  };
})
