{
  lib,
  argcomplete,
  buildPythonPackage,
  fetchPypi,
  jq,
  pytestCheckHook,
  pyyaml,
  setuptools,
  setuptools-scm,
  replaceVars,
  tomlkit,
  xmltodict,
  hatchling,
  hatch-vcs,
}:

buildPythonPackage rec {
  pname = "yq";
  version = "4.4.5";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-4XshqSfQSuM/YacoQ1G2mwpTm/tzuFKgSpB7ebzRXeI=";
  };

  patches = [
    (replaceVars ./jq-path.patch {
      jq = "${lib.getBin jq}/bin/jq";
    })
  ];

  build-system = [
    setuptools
    setuptools-scm
    hatchling
    hatch-vcs
  ];

  dependencies = [
    argcomplete
    pyyaml
    tomlkit
    xmltodict
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  enabledTestPaths = [ "test/test.py" ];

  disabledTests = [
    # This failed test prevents building, upstream changed it after 4.4.5:
    # https://github.com/kislyuk/yq/commit/899739ad93986fdf051e13190cd85afea59523c5.
    # TODO: remove this omission at the next release update.
    "test_yaml_merge_expansion_defense"
  ];

  pythonImportsCheck = [ "yq" ];

  meta = {
    description = "Command-line YAML/XML/TOML processor - jq wrapper for YAML, XML, TOML documents";
    homepage = "https://github.com/kislyuk/yq";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      SuperSandro2000
    ];
    mainProgram = "yq";
  };
}
