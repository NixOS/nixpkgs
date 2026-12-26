{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  # build-system
  hatchling,
  hatch-fancy-pypi-readme,
  # dependencies
  cappa,
  lxml,
  inline-snapshot,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "yaxmldiff";
  version = "0.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "latk";
    repo = "yaxmldiff.py";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bLqb/a0z7jajo2XUdvAJckLKyUC6KDByvd3yKVlps5c=";
  };

  build-system = [
    hatchling
    hatch-fancy-pypi-readme
  ];

  dependencies = [
    cappa
    lxml
  ];

  nativeCheckInputs = [
    inline-snapshot
    pytestCheckHook
  ];

  meta = {
    description = "Yet Another XML Differ";
    homepage = "https://github.com/latk/yaxmldiff.py";
    changelog = "https://github.com/latk/yaxmldiff.py/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ sigmanificient ];
  };
})
