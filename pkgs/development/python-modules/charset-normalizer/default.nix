{
  lib,
  aiohttp,
  buildPythonPackage,
  cython,
  fetchFromGitHub,
  pytestCheckHook,
  requests,
  setuptools,
  stdenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "charset-normalizer";
  version = "3.5.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jawah";
    repo = "charset_normalizer";
    tag = finalAttrs.version;
    hash = "sha256-yRz/j6uAazRuVDIEE9PXCM/Nar4kSuGl2DR0OB313e0=";
  };

  pythonRelaxBuildSystem = [
    "setuptools"
  ];

  build-system = [
    cython
    setuptools
  ];

  env.CHARSET_NORMALIZER_USE_CYTHON = "1";

  nativeBuildInputs = lib.optionals stdenv.cc.isClang [ stdenv.cc.cc.libllvm ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "charset_normalizer" ];

  passthru.tests = {
    inherit aiohttp requests;
  };

  meta = {
    description = "Python module for encoding and language detection";
    homepage = "https://charset-normalizer.readthedocs.io/";
    changelog = "https://github.com/jawah/charset_normalizer/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "normalizer";
  };
})
