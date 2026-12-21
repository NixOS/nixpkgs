{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  tqdm,
}:

buildPythonPackage rec {
  pname = "semchunk";
  version = "4.1.1";
  pyproject = true;

  # Upstream has no git tag for 4.1.1:
  # https://github.com/isaacus-dev/semchunk/issues/26
  src = fetchPypi {
    inherit pname version;
    hash = "sha256-8n3IVxag6VCaP5nHi5YcxHazEg7+cR7pqalQ7RvQ+Lo=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    tqdm
  ];

  pythonImportsCheck = [
    "semchunk"
  ];

  meta = {
    description = "Fast, lightweight and easy-to-use Python library for splitting text into semantically meaningful chunks";
    changelog = "https://github.com/isaacus-dev/semchunk/blob/main/CHANGELOG.md";
    homepage = "https://github.com/isaacus-dev/semchunk";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ booxter ];
  };
}
