{
  lib,
  stdenv,
  fetchFromGitHub,
  python3Packages,
  qt6,
  testers,
  gitUpdater,
  udevCheckHook,
  withGui ? true,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "snagboot";
  version = "3.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bootlin";
    repo = "snagboot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5IHUiTLbWOxq3III/ToBabW9PLvngdZ+X+5i9c33ZlA=";
  };

  postPatch = ''
    sed -i '/^PySide6_\(Addons\|Essentials\) /d' src/snagfactory/gui-requirements.txt
  '';

  build-system = with python3Packages; [
    setuptools
  ];

  nativeBuildInputs = [
    udevCheckHook
  ]
  ++ lib.optionals withGui [
    qt6.wrapQtAppsHook
  ];

  buildInputs =
    lib.optionals withGui [
      qt6.qtbase
      qt6.qtdeclarative
    ]
    ++ lib.optionals (withGui && stdenv.hostPlatform.isLinux) [
      qt6.qtwayland
    ];

  dependencies =
    with python3Packages;
    [
      pyyaml
      pyusb
      pyserial
      tftpy
      crccheck
      libfdt
      packaging
      xmodem
    ]
    ++ lib.optionals withGui [
      pyside6
    ];

  pythonRemoveDeps = [ "pylibfdt" ];

  dontWrapQtApps = true;

  preFixup = lib.optionalString withGui ''
    makeWrapperArgs+=("''${qtWrapperArgs[@]}")
  '';

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
  ];

  enabledTestPaths = [
    "tests/fastboot_uboot.py"
    "tests/protocols_fastboot.py"
    "tests/recovery_th1520.py"
  ];

  pythonImportsCheck = [
    "snagrecover"
    "snagflash"
  ];

  postInstall =
    lib.optionalString (!withGui) ''
      rm $out/bin/snagfactory
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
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
      package = finalAttrs.finalPackage;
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
