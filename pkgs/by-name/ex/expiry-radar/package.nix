{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "expiry-radar";
  version = "0.3.1";
  pyproject = true;

  src = fetchPypi {
    pname = "expiry_radar";
    inherit (finalAttrs) version;
    hash = "sha256-0SWNvVg/74+SDO8g2ux71aQYKuD7Ewrh2CfC2tgFWPY=";
  };

  build-system = with python3Packages; [ setuptools ];

  pythonImportsCheck = [ "expiry_radar" ];

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/expiry-radar --help > /dev/null

    runHook postInstallCheck
  '';

  meta = {
    description = "Find expiring certificates, JWTs and hardcoded valid-until dates in a repo before they break it";
    homepage = "https://github.com/RakTikoo/expiry-radar";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ RakTikoo ];
  };
})
