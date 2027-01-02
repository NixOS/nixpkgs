{
  lib,
  fetchFromGitHub,
  fetchpatch,
  python3Packages,
}:

python3Packages.buildPythonApplication {
  pname = "witnessme";
  version = "0-unstable-2023-12-06";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "byt3bl33d3r";
    repo = "WitnessMe";
    # https://github.com/byt3bl33d3r/WitnessMe/issues/47
    rev = "16d4a377eba653315e827b0af686b948681be301";
    hash = "sha256-CMbeGLwXqpeB31x1j8qU8Bbi3EHEmLokDtqbQER1gEA=";
  };

  patches = [
    # Switch to poetry-core, https://github.com/byt3bl33d3r/WitnessMe/pull/48
    (fetchpatch {
      name = "switch-poetry-core.patch";
      url = "https://github.com/byt3bl33d3r/WitnessMe/commit/147ce9fc7c9ac84712aa1ba2f7073bc2f29c8afe.patch";
      hash = "sha256-ZcIt/ueLgVlZePgxYljRFtvF5t2zlB80HsNyjheCnxI=";
    })
  ];

  # pkg_resources is no longer shipped with setuptools
  postPatch = ''
    substituteInPlace witnessme/signatures.py witnessme/reporting.py \
      --replace-fail \
        "import pkg_resources" \
        "import os" \
      --replace-fail \
        "pkg_resources.resource_filename(__name__, " \
        "os.path.join(os.path.dirname(__file__), "
  '';

  build-system = with python3Packages; [
    poetry-core
  ];

  pythonRelaxDeps = true;
  dependencies = with python3Packages; [
    aiodns
    aiofiles
    aiosqlite
    fastapi
    imgcat
    jinja2
    lxml
    prompt-toolkit
    pydantic
    pyppeteer
    python-multipart
    pyyaml
    terminaltables
    uvicorn
    xmltodict
  ];

  nativeCheckInputs = with python3Packages; [
    httpx
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "witnessme"
  ];

  disabledTestPaths = [
    # Tests require network access
    "tests/test_api.py"
    "tests/test_grab.py"
    "tests/test_scan.py"
    "tests/test_target_parsing.py"
  ];

  meta = {
    description = "Web Inventory tool";
    homepage = "https://github.com/byt3bl33d3r/WitnessMe";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "witnessme";
  };
}
