{
  lib,
  argparse-dataclass,
  buildPythonPackage,
  dpath,
  fetchFromGitHub,
  numpy,
  pytestCheckHook,
  pyyaml,
  uv-build,
}:

buildPythonPackage rec {
  pname = "yte";
  version = "1.9.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "yte-template-engine";
    repo = "yte";
    tag = "v${version}";
    hash = "sha256-8iThmrzIDIVJ5K+bk+x9J2NBkOR5se9t8WWT/DJRisA=";
  };

  build-system = [ uv-build ];

  dependencies = [
    dpath
    argparse-dataclass
    pyyaml
  ];

  nativeCheckInputs = [
    numpy
    pytestCheckHook
  ];

  pythonImportsCheck = [ "yte" ];

  preCheck = ''
    # The CLI test need yte on the PATH
    export PATH=$out/bin:$PATH
  '';

  meta = {
    description = "YAML template engine with Python expressions";
    homepage = "https://github.com/yte-template-engine/yte";
    changelog = "https://github.com/yte-template-engine/yte/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "yte";
  };
}
