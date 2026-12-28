{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hypothesis,
  pytest-xdist,
  pytestCheckHook,
  sortedcollections,
  sortedcontainers,
  ty,
  typing-extensions,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "bidict";
  version = "0.24.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jab";
    repo = "bidict";
    tag = "v${finalAttrs.version}";
    hash = "sha256-usY8oJoU72IXS1Um46Eir1aHGjZRuwipHAQ6uACyJEg=";
  };

  build-system = [ uv-build ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv_build>=0.8.13,<0.12" "uv_build"
  '';

  nativeCheckInputs = [
    hypothesis
    pytest-xdist
    pytestCheckHook
    sortedcollections
    sortedcontainers
    ty
    typing-extensions
  ];

  pythonImportsCheck = [ "bidict" ];

  meta = {
    homepage = "https://bidict.readthedocs.io";
    changelog = "https://bidict.readthedocs.io/changelog.html";
    description = "Bidirectional mapping library for Python";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      jab
      jakewaksbaum
    ];
  };
})
