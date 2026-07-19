{
  buildPythonPackage,
  fetchFromGitHub,

  bleak,
  bleak-retry-connector,
  cryptography,
  pycryptodome,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "solixble";
  version = "3.9.0";

  src = fetchFromGitHub {
    owner = "flip-dots";
    repo = "SolixBLE";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7tgQHYagJi3ECiW/gQzx+ptx7KHdWyHSXOfk5cnaGOs=";
  };

  pyproject = true;
  build-system = [ setuptools ];

  propagatedBuildInputs = [
    bleak
    bleak-retry-connector
    cryptography
    pycryptodome
  ];
})
