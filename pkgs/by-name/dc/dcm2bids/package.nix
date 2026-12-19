{
  lib,
  python3Packages,
  fetchFromGitHub,
  dcm2niix,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "dcm2-bids";
  version = "3.3.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "UNFmontreal";
    repo = "Dcm2Bids";
    tag = finalAttrs.version;
    hash = "sha256-IPXevRDE3xHJVpqBt+BqOxte3mnbc2uJI0JXTf5YvBI=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  propagatedBuildInputs = [ dcm2niix ];

  pythonImportsCheck = [
    "dcm2bids"
  ];

  meta = {
    description = "Reorganise NIfTI files from dcm2niix into the Brain Imaging Data Structure";
    homepage = "https://unfmontreal.github.io/Dcm2Bids";
    changelog = "https://github.com/UNFmontreal/Dcm2Bids/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ bcdarwin ];
    mainProgram = "dcm2bids";
  };
})
