{
  lib,
  python3Packages,
  fetchFromGitHub,
  cabextract,
  zstd,
  nix-update-script,
  testers,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "wudrivers";
  version = "0.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "birkskyum";
    repo = "wudrivers";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Cxz+KVExoPxtkkmXur6a3uSo3tW4i6WUFojfDoy+QkY=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      cabextract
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
    "wudrivers"
  ];

  passthru = {
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Download Windows Update driver bundles and install device-tree firmware";
    homepage = "https://github.com/birkskyum/wudrivers";
    changelog = "https://github.com/birkskyum/wudrivers/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ birkskyum ];
    mainProgram = "wudrivers";
    platforms = lib.platforms.unix;
  };
})
