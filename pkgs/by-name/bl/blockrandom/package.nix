{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "blockrandom";
  version = "0.1.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-9L+9P7OhcYRXWRecn474lx/axJxGV52dAn6OFTLUHVI=";
  };

  build-system = with python3Packages; [ setuptools ];

  pythonImportsCheck = [ "blockrandom" ];

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/blockrandom --help > /dev/null

    runHook postInstallCheck
  '';

  meta = {
    description = "Seeded permuted-block randomization lists for small clinical trials, with a sealed list and an audit log";
    homepage = "https://github.com/RakTikoo/blockrandom";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ RakTikoo ];
  };
})
