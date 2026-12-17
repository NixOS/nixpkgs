{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "ci-command-truth";
  version = "0.4.1";
  pyproject = true;

  src = fetchPypi {
    pname = "ci_command_truth";
    inherit (finalAttrs) version;
    hash = "sha256-RDgbs2NAbwCXZhc+4iltnmjcvVabKAqPxzfy4baxTwU=";
  };

  build-system = with python3Packages; [ setuptools ];

  pythonImportsCheck = [ "ci_command_truth" ];

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/ci-command-truth --help > /dev/null

    runHook postInstallCheck
  '';

  meta = {
    description = "Verify that every run: command in GitHub workflows actually exists: npm/make/just/task targets, script files and python -m modules";
    homepage = "https://github.com/RakTikoo/ci-command-truth";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ RakTikoo ];
  };
})
