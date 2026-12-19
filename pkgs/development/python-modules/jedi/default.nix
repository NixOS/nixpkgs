{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  pythonAtLeast,

  # build-system
  setuptools,

  # dependencies
  parso,

  # tests
  attrs,
  cacert,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "jedi";
  version = "0.20.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "davidhalter";
    repo = "jedi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QiVcbwrkzsA38fDGZmjG2BLCoJypHGp+EGizpVbtbvs=";
    fetchSubmodules = true;
  };

  build-system = [ setuptools ];

  dependencies = [ parso ];

  nativeCheckInputs = [
    attrs
    cacert
    pytestCheckHook
  ];

  preCheck = ''
    export HOME=$TMPDIR
  '';

  disabledTests = lib.optionals stdenv.hostPlatform.isDarwin [
    # sensitive to platform, causes false negatives on darwin
    "test_import"
  ];

  meta = {
    changelog = "https://github.com/davidhalter/jedi/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    description = "Autocompletion tool for Python that can be used for text editors";
    homepage = "https://github.com/davidhalter/jedi";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
