{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "ao3downloader";
  version = "2026.12.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nianeyna";
    repo = "ao3downloader";
    tag = "v${finalAttrs.version}";
    hash = "sha256-McnScjG/6NXy+JjNIpOU/ZCxntAtRgQ6Yqw+LsmaYds=";
  };

  build-system = with python3Packages; [
    hatchling
  ];

  dependencies = with python3Packages; [
    beautifulsoup4
    mobi
    pypdf
    requests
    tqdm
    unidecode
  ];

  pythonRelaxDeps = [
    # upstream is avoiding upgrade to support x86_64-darwin
    # which we no longer support anyway
    "cryptography"
  ];

  pythonImportsCheck = [
    "ao3downloader"
  ];

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
    syrupy
  ];

  meta = {
    description = "Utility for downloading fanfiction in bulk from the Archive of Our Own";
    changelog = "https://github.com/nianeyna/ao3downloader/releases/tag/v${finalAttrs.version}";
    mainProgram = "ao3downloader";
    homepage = "https://nianeyna.github.io/ao3downloader/";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [
      samasaur
      sempiternal-aurora
    ];
  };
})
