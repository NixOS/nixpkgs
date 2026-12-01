{
  lib,
  stdenv,
  fetchFromGitHub,
  python3Packages,
  snagboot,
  testers,
  gitUpdater,
  udevCheckHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "snagboot";
  version = "3.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bootlin";
    repo = "snagboot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0xAd7damKXx/dpf47u1YFoyp1sJzhLfAjdlExGjXn+c=";
  };

  postPatch = ''
    sed -i '/^PySide6_\(Addons\|Essentials\) /d' src/snagfactory/gui-requirements.txt
  '';

  build-system = with python3Packages; [
    setuptools
  ];

  nativeBuildInputs = [
    udevCheckHook
  ];

  dependencies = with python3Packages; [
    pyyaml
    pyusb
    pyserial
    tftpy
    crccheck
    libfdt
    packaging
    xmodem
  ];

  pythonRemoveDeps = [ "pylibfdt" ];

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
  ];

  enabledTestPaths = [
    "tests/fastboot_uboot.py"
    "tests/protocols_fastboot.py"
  ];

  pythonImportsCheck = [
    "snagrecover"
    "snagflash"
  ];

  optional-dependencies = with python3Packages; {
    gui = [ pyside6 ];
  };

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    rules="src/snagrecover/50-snagboot.rules"
    if [ ! -f "$rules" ]; then
        echo "$rules is missing, must update the Nix file."
        exit 1
    fi

    mkdir -p "$out/lib/udev/rules.d"
    cp "$rules" "$out/lib/udev/rules.d/50-snagboot.rules"
  '';

  passthru = {
    updateScript = gitUpdater {
      rev-prefix = "v";
      ignoredVersions = ".(rc|beta).*";
    };

    tests.version = testers.testVersion {
      package = snagboot;
      command = "snagrecover --version";
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    homepage = "https://github.com/bootlin/snagboot";
    description = "Generic recovery and reflashing tool for embedded platforms";
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [ otavio ];
  };
})
