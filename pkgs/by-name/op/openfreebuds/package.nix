{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  python3Packages,
  qt6Packages,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "openfreebuds";
  version = "0.19.0";

  src = fetchFromGitHub {
    owner = "melianmiko";
    repo = "OpenFreebuds";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+Kw4Mfvvb8cXL92CrmX2RiSLSR9ByleTb3uIxvBn8zw=";
  };

  pyproject = true;

  pythonRelaxDeps = true;

  build-system = with python3Packages; [
    pdm-backend
    pyqt6
  ];

  nativeBuildInputs = [
    qt6Packages.wrapQtAppsHook
    qt6Packages.qttools
  ];

  buildInputs = [ qt6Packages.qtbase ];

  nativeCheckInputs = with python3Packages; [
    pytest-asyncio
    pytestCheckHook
  ];

  enabledTestPaths = [
    "openfreebuds/driver/huawei/test/"
    "openfreebuds/test/test_event_bus.py"
  ];

  dependencies =
    with python3Packages;
    (
      [
        aiocmd
        aiohttp
        dbus-next
        pillow
        psutil
        pynput
        pyqt6
        pyyaml
        qasync
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        pyobjc-framework-CoreBluetooth
        pyobjc-framework-ApplicationServices
      ]
    );

  preBuild = ''
    find openfreebuds_qt/designer -name "*.ui" | while read ui_file; do
      py_file="''${ui_file%.ui}.py"
      pyuic6 "$ui_file" -o "$py_file"
    done

    lrelease openfreebuds_qt/assets/i18n/*.ts
  '';

  preFixup = ''
    makeWrapperArgs+=("''${qtWrapperArgs[@]}")
  '';

  postInstall = ''
    mkdir -p "$out/share/applications"
    mv openfreebuds_qt/assets/pw.mmk.OpenFreebuds.desktop "$out/share/applications"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/melianmiko/OpenFreebuds/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    description = "Open source app for HUAWEI FreeBuds";
    homepage = "https://github.com/melianmiko/OpenFreebuds";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.znaniye ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
