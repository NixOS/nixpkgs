{
  lib,
  buildPythonPackage,
  fetchPypi,

  # build-system
  hatchling,

  # dependencies
  chromadb,
  huggingface-hub,
  numpy,
  python-dateutil,
  pyyaml,
  tokenizers,
}:

buildPythonPackage rec {
  pname = "mempalace";
  version = "3.12.0";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-9UzTHQUPyMdrqCK8ML6TWA7LuDinpQozXZoRkr0n0zU=";
  };

  build-system = [ hatchling ];

  dependencies = [
    chromadb
    huggingface-hub
    numpy
    python-dateutil
    pyyaml
    tokenizers
  ];

  pythonImportsCheck = [ "mempalace" ];

  meta = with lib; {
    description = "Give your AI a memory — mine projects and conversations into a searchable palace";
    homepage = "https://github.com/MemPalace/mempalace";
    license = licenses.mit;
    mainProgram = "mempalace";
    maintainers = with lib.maintainers; [ paulfariello ];
  };
}
