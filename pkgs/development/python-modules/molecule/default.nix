{
  lib,
  ansible-compat,
  ansible-core,
  buildPythonPackage,
  click,
  enrich,
  fetchFromGitHub,
  jinja2,
  jsonschema,
  molecule,
  molecule-plugins,
  packaging,
  pluggy,
  pyyaml,
  rich,
  setuptools,
  setuptools-scm,
  testers,
  wcmatch,
  withPlugins ? true,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "molecule";
  version = "26.12.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ansible";
    repo = "molecule";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bpX8CJbFDzPw+20ctW8xL7JZ2Q+Fxd3sQi9FOZXaSLc=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    ansible-compat
    ansible-core
    click
    enrich
    jinja2
    jsonschema
    packaging
    pluggy
    pyyaml
    rich
    wcmatch
  ]
  ++ lib.optional withPlugins molecule-plugins;

  pythonImportsCheck = [ "molecule" ];

  # tests can't be easily run without installing things from ansible-galaxy
  doCheck = false;

  passthru.tests.version =
    (testers.testVersion {
      package = molecule;
      command = "PY_COLORS=0 ${finalAttrs.pname} --version";
    }).overrideAttrs
      (old: {
        # workaround the error: Permission denied: '/homeless-shelter'
        nativeBuildInputs = old.nativeBuildInputs ++ [ writableTmpDirAsHomeHook ];
      });

  meta = {
    description = "Aids in the development and testing of Ansible roles";
    homepage = "https://github.com/ansible/molecule";
    changelog = "https://github.com/ansible/molecule/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "molecule";
  };
})
