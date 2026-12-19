{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  qt6,
  makeWrapper,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "oranglauncher";
  version = "10.1.0";
  pyproject = false;
  src = fetchFromGitHub {
    owner = "Orang-Studio";
    repo = "OrangLaunch";
    tag = finalAttrs.version;
    hash = "sha256-FFrSEsYsa0+CrUCM2zSav8rdTf7f1sfhl0Plu///TY0=";
  };

  postPatch = ''
    substituteInPlace launcher.py \
      --replace-fail "def check_for_updates():" "def check_for_updates():
        return False, CURRENT_VERSION, None, None"
  '';

  nativeBuildInputs = [
    makeWrapper
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwebengine
    qt6.qtmultimedia
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ qt6.qtwayland ];

  dependencies = with python3Packages; [
    pyside6
    requests
    pysocks
    cryptography
  ];

  dontBuild = true;
  dontWrapQtApps = true;
  dontWrapPythonPrograms = true;
  installPhase = ''
    runHook preInstall

    install -Dm644 launcher.py $out/share/oranglauncher/launcher.py
    cp -r oranglauncher $out/share/oranglauncher/
    install -Dm644 packaging/assets/oranglauncher.desktop -t $out/share/applications
    install -Dm644 packaging/assets/oranglauncher-mime.xml $out/share/mime/packages/oranglauncher.xml
    install -Dm644 oranglauncher/images/orange.png $out/share/icons/hicolor/256x256/apps/oranglauncher.png
    runHook postInstall
  '';

  postFixup = ''
    makeWrapper ${python3Packages.python.interpreter} $out/bin/oranglauncher \
      --add-flags $out/share/oranglauncher/launcher.py \
      --prefix PYTHONPATH : "$PYTHONPATH" \
      "''${qtWrapperArgs[@]}"
  '';

  meta = {
    description = "Modular Minecraft launcher with modpack and profile management";
    homepage = "https://github.com/Orang-Studio/OrangLaunch";
    changelog = "https://github.com/Orang-Studio/OrangLaunch/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ adasjusk ];
    mainProgram = "oranglauncher";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
