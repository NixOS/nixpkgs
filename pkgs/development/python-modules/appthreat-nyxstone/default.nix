{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  libxml2,
  llvmPackages,
  nanobind_3,
  pytestCheckHook,
  python,
  setuptools,
  zlib,
}:

buildPythonPackage (finalAttrs: {
  pname = "appthreat-nyxstone";
  version = "0.3.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AppThreat";
    repo = "nyxstone";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ySOmQGo+XVIKUbIiVzpjsTVhYHzB32205QCYycRRob0=";
  };

  sourceRoot = "${finalAttrs.src.name}/bindings/python";

  postPatch = ''
    # setuptools rejects absolute paths in Extension(sources=...)
    substituteInPlace setup.py \
      --replace-fail \
        'NANOBIND_LIB = os.path.join(nanobind.source_dir(), "nb_combined.cpp")' \
        'NANOBIND_LIB = "nanobind-src/nb_combined.cpp"'
  '';

  preBuild = ''
    cp -rL "$(${python.pythonOnBuildForHost.interpreter} -c 'import nanobind; print(nanobind.source_dir())')" nanobind-src
  '';

  build-system = [
    nanobind_3
    setuptools
  ];

  nativeBuildInputs = [
    llvmPackages.llvm.dev
  ];

  buildInputs = [
    libxml2
    llvmPackages.llvm
    zlib
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  postCheck = ''
    ${python.interpreter} tests/smoke.py
    ${python.interpreter} tests/test.py
  '';

  pythonImportsCheck = [
    "nyxstone"
    "nyxstone_cpp"
  ];

  meta = {
    description = "Python bindings for the nyxstone assembler and disassembler with structured disassembly";
    homepage = "https://github.com/AppThreat/nyxstone";
    changelog = "https://github.com/AppThreat/nyxstone/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
  };
})
