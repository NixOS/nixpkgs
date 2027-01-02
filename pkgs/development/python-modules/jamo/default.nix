{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # tests
  pytestCheckHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "jamo";
  version = "0.4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "JDongian";
    repo = "python-jamo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QHI3Rqf1aQOsW49A/qnIwRnPuerbtyerf+eWIiEvyho=";
  };

  postPatch = ''
    cat jamo/__init__.py
    substituteInPlace jamo/__init__.py \
      --replace-fail \
        "__version__ = '0.4.2'" \
        "__version__ = '${finalAttrs.version}'"
  '';

  build-system = [
    setuptools
  ];

  pythonImportsCheck = [ "jamo" ];

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    description = "Hangul syllable decomposition and synthesis using jamo";
    homepage = "https://github.com/JDongian/python-jamo";
    changelog = "https://github.com/JDongian/python-jamo/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    teams = [ lib.teams.tts ];
  };
})
