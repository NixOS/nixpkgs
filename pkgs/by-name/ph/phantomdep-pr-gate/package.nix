{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "phantomdep-pr-gate";
  version = "0.3.1";
  pyproject = true;

  src = fetchPypi {
    pname = "phantomdep_pr_gate";
    inherit (finalAttrs) version;
    hash = "sha256-aHRsdck5MBSyqBmVYTOQDjpgpLdU6AdHEoY1Xl2zmT8=";
  };

  build-system = with python3Packages; [ setuptools ];

  pythonImportsCheck = [ "phantomdep" ];

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/phantomdep --help > /dev/null

    runHook postInstallCheck
  '';

  meta = {
    description = "Audit the dependencies a pull request adds for phantom packages, typosquats and newborn names on npm and PyPI";
    homepage = "https://github.com/RakTikoo/phantomdep-pr-gate";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ RakTikoo ];
    mainProgram = "phantomdep";
  };
})
