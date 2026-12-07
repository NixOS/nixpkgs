{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hatch-vcs,
  hatch-requirements-txt,
  ansible-pylibssh,
  colorama,
  jc,
  pytest,
  pyyaml,
  gitUpdater,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytest-mh";
  version = "1.0.31";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "next-actions";
    repo = "pytest-mh";
    tag = finalAttrs.version;
    hash = "sha256-pZq3+WXXV3r3BwxzD2JjPTteH08JZPQ0rWsDToa6B5o=";
  };

  build-system = [
    hatchling
    hatch-vcs
    hatch-requirements-txt
  ];

  dependencies = [
    ansible-pylibssh
    colorama
    jc
    pytest
    pyyaml
  ];

  # Patch requirements.txt out of the package
  postInstall = ''
    rm -f $out/lib/python*/site-packages/requirements.txt
  '';

  passthru.updateScript = gitUpdater { };

  meta = {
    description = "pytest plugin that allows you to run shell commands and scripts over SSH on remote Linux or Windows hosts";
    homepage = "https://github.com/next-actions/pytest-mh";
    changelog = "https://github.com/next-actions/pytest-mh/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ joaosreis ];
  };
})
