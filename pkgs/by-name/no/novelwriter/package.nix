{
  lib,
  stdenv,
  python3,
  fetchFromGitHub,
  qt6,
  wrapGAppsHook3,
  nix-update-script,
}:
let
  version = "26.2.3";
in
python3.pkgs.buildPythonApplication {
  pname = "novelwriter";
  inherit version;
  pyproject = true;

  src = fetchFromGitHub {
    owner = "saga-soft";
    repo = "novelWriter";
    tag = "v${version}";
    hash = "sha256-cAhqOTlwdhZpBHDxguKzdgvDjLKVIxIGGb1BOymWW5g=";
  };

  nativeBuildInputs = [
    qt6.wrapQtAppsHook
    wrapGAppsHook3 # Required for file chooser schema
  ];
  buildInputs = [
    qt6.qtbase
  ];

  build-system = with python3.pkgs; [ setuptools ];
  dependencies = with python3.pkgs; [
    pyqt6
    pyenchant
    qt6.qtsvg
  ];

  # See setup/debian/install
  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir -p $out/share/icons
    cp -r setup/data/hicolor $out/share/icons

    install -Dm644 setup/data/novelwriter.desktop -t $out/share/applications
    install -Dm644 setup/data/x-novelwriter-project.xml -t $out/share/mime/packages
  '';

  dontWrapQtApps = true;
  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
    makeWrapperArgs+=("''${qtWrapperArgs[@]}")
  '';

  passthru.updateScript = nix-update-script {
    # Stable releases only
    extraArgs = [
      "--version-regex"
      "^v([0-9.]+)$"
    ];
  };

  meta = {
    description = "Open source plain text editor designed for writing novels";
    homepage = "https://novelwriter.io";
    changelog = "https://github.com/saga-soft/novelWriter/blob/main/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ pluiedev ];
    mainProgram = "novelwriter";

    platforms = with lib.platforms; unix ++ windows;
    broken = stdenv.hostPlatform.isDarwin; # TODO awaiting build instructions for Darwin
  };
}
