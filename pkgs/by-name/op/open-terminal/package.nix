{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "open-terminal";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.17.7";
=======
<<<<<<< HEAD
  version = "0.17.7";
=======
  version = "0.19.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.19.1";
=======
  version = "0.17.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "open-webui";
    repo = "open-terminal";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-qi0Gme+8267nHRfXvvwQIDmtX8vIBXfN2vivud/PngU=";
=======
<<<<<<< HEAD
    hash = "sha256-qi0Gme+8267nHRfXvvwQIDmtX8vIBXfN2vivud/PngU=";
=======
    hash = "sha256-QL9dK6ArTfYBVbS66FfrHtyCeaNqFQoHw23fbG4RA/g=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-QL9dK6ArTfYBVbS66FfrHtyCeaNqFQoHw23fbG4RA/g=";
=======
    hash = "sha256-qi0Gme+8267nHRfXvvwQIDmtX8vIBXfN2vivud/PngU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = with python3Packages; [ hatchling ];

  dependencies =
    with python3Packages;
    [
      aiofiles
      click
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      fastapi
      httpx
      ipykernel
      nbclient
      openpyxl
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      dbus-next
      fastapi
      httpx
      mss
      openpyxl
      pillow
      psutil
      pyautogui
      pyperclip
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      fastapi
      httpx
      ipykernel
      nbclient
      openpyxl
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      pypdf
      python-docx
      python-multipart
      python-pptx
      striprtf
      uvicorn
<<<<<<< HEAD
<<<<<<< HEAD
      xlrd
    ]
    ++ uvicorn.optional-dependencies.standard;
=======
<<<<<<< HEAD
<<<<<<< HEAD
      xlrd
    ]
    ++ uvicorn.optional-dependencies.standard;
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      watchfiles
      websockets
      xlrd
    ]
    ++ uvicorn.optional-dependencies.standard
    ++ finalAttrs.passthru.optional-dependencies.notebooks;

  pythonRelaxDeps = [ "pyautogui" ];

  optional-dependencies = with python3Packages; {
    notebooks = [
      ipykernel
      nbclient
    ];
  };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      xlrd
    ]
    ++ uvicorn.optional-dependencies.standard;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # No python tests nor --version flag
  doCheck = false;

  pythonImportsCheck = [
    "open_terminal"
    "open_terminal.cli"
    "open_terminal.utils.notebooks"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Self-hosted remote terminal API for AI agents, used by Open WebUI";
    homepage = "https://github.com/open-webui/open-terminal";
    changelog = "https://github.com/open-webui/open-terminal/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      liberodark
      julm
    ];
    mainProgram = "open-terminal";
    platforms = lib.platforms.linux;
  };
})
