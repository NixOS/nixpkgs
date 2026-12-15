{
  lib,
  buildPythonPackage,
  dulwich,
  fetchFromGitHub,
  gitpython,
  requests,
  setuptools-scm,
  voluptuous,
}:

buildPythonPackage rec {
  pname = "dvc-studio-client";
  version = "0.24.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "treeverse";
    repo = "dvc-studio-client";
    tag = version;
    hash = "sha256-zdvnE3FWw2p6uNrInrqX/fyuyu6Q+A6FndJXWnkDPUM=";
  };

  build-system = [ setuptools-scm ];

  dependencies = [
    dulwich
    gitpython
    requests
    voluptuous
  ];

  pythonImportsCheck = [ "dvc_studio_client" ];

  # Tests try to access network
  doCheck = false;

  meta = {
    description = "Library to post data from DVC/DVCLive to Iterative Studio";
    homepage = "https://github.com/treeverse/dvc-studio-client";
    changelog = "https://github.com/treeverse/dvc-studio-client/releases/tag/${src.tag}";
    license = lib.licenses.asl20;
  };
}
