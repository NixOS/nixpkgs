{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  bleak,
  bleak-retry-connector,
  cryptography,
  pycryptodome,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "SolixBLE";
  version = "3.9.0";

  src = fetchFromGitHub {
    owner = "flip-dots";
    repo = "SolixBLE";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7tgQHYagJi3ECiW/gQzx+ptx7KHdWyHSXOfk5cnaGOs=";
  };

  pyproject = true;
  build-system = [ setuptools ];

  dependencies = [
    bleak
    bleak-retry-connector
    cryptography
    pycryptodome
  ];

  pythonImportsCheck = [
    "SolixBLE"
  ];

  meta = {
    description = "Library to monitor and controll Anker Solix Power stations";
    homepage = "https://github.com/flip-dots/SolixBLE";
    changelog = "https://github.com/flip-dots/SolixBLE/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      hensoko
    ];
  };
})
