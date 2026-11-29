{
  lib,
  python3Packages,
  fetchFromGitHub,
  _7zz,
  innoextract,
  msitools,
  zstd,
  nix-update-script,
  testers,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "armpc-firmware";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "birkskyum";
    repo = "armpc-firmware";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Bsbol9hLYkWELhXIQtq1wMPJdFwghBz7r1268kH4RII=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      _7zz
      innoextract
      msitools
      zstd
    ])
  ];

  nativeCheckInputs = [
    python3Packages.unittestCheckHook
  ];

  unittestFlags = [
    "-s"
    "tests"
    "-v"
  ];

  pythonImportsCheck = [
    "armpc_firmware"
  ];

  passthru = {
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Install missing ARM PC firmware from OEM driver packs and Windows Update";
    homepage = "https://github.com/birkskyum/armpc-firmware";
    changelog = "https://github.com/birkskyum/armpc-firmware/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ birkskyum ];
    mainProgram = "armpc-firmware";
    platforms = lib.platforms.unix;
  };
})
