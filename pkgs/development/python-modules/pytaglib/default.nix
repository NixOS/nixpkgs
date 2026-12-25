{
  lib,
  buildPythonPackage,
  cmake,
  cython,
  cython-cmake,
  fetchFromGitHub,
  ninja,
  pytestCheckHook,
  scikit-build-core,
  taglib,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytaglib";
  version = "4.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "supermihi";
    repo = "pytaglib";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QQ/kSuu1BUQBIC8Pk2wDqe2PuuSjVYyhME1wHVUmpgM=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "cython==3.3.2" "cython"
  '';

  build-system = [
    cython
    cython-cmake
    scikit-build-core
  ];

  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [
    taglib
  ];

  dontUseCmakeConfigure = true;

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "taglib" ];

  meta = {
    description = "Python bindings for the Taglib audio metadata library";
    homepage = "https://github.com/supermihi/pytaglib";
    changelog = "https://github.com/supermihi/pytaglib/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ mrkkrp ];
    mainProgram = "pyprinttags";
  };
})
