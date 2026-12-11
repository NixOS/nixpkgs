{
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  lib,
  prettytable,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "psptool";
  version = "3.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PSPReverse";
    repo = "PSPTool";
    tag = finalAttrs.version;
    hash = "sha256-Lw1YZ6gjq9fPRo4btjcJaa3yC8/LSmjvmpXiw29m1as=";
  };

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    cryptography
    prettytable
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  pythonImportChecks = [ "psptool.PSPTool" ];
=======
<<<<<<< HEAD
  pythonImportChecks = [ "psptool.PSPTool" ];
=======
  pythonImportsCheck = [ "psptool" ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pythonImportsCheck = [ "psptool" ];
=======
  pythonImportChecks = [ "psptool.PSPTool" ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeCheckInputs = [
    pytestCheckHook
    versionCheckHook
  ];

  # needed for cli test
  preCheck = ''
    export PATH="$PATH:$out/bin"
  '';

  disabledTestPaths = [
    # the integration test require ROM files from a private submodule
    "tests/integration"
  ];

  meta = {
    description = "PSPTool is a tool for dealing with AMD binary blobs";
    homepage = "https://github.com/PSPReverse/PSPTool";
    license = lib.licenses.gpl3Plus;
    mainProgram = "psptool";
    maintainers = with lib.maintainers; [
      nmetschke
    ];
  };
})
