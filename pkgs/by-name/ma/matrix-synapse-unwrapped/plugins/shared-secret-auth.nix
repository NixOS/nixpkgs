{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  matrix-synapse-unwrapped,
  twisted,
}:

buildPythonPackage rec {
  pname = "shared-secret-authenticator";
  version = "2.0.3";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "devture";
    repo = "matrix-synapse-shared-secret-auth";
    rev = version;
    sha256 = "sha256-ZMEUBC2Y4J1+4tHfsMxqzTO/P1ef3aB81OAhEs+Tdc4=";
  };

  # The 2.0.3 tag did not bump the version in setup.py.
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail 'version="2.0.2"' 'version="${version}"'
  '';

  doCheck = false;
  pythonImportsCheck = [ "shared_secret_authenticator" ];

  buildInputs = [ matrix-synapse-unwrapped ];
  propagatedBuildInputs = [ twisted ];

  meta = {
    description = "Shared Secret Authenticator password provider module for Matrix Synapse";
    homepage = "https://github.com/devture/matrix-synapse-shared-secret-auth";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ sumnerevans ];
  };
}
