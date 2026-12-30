{
  stdenv,
  lib,
  qt6,
  fetchFromGitHub,
  python3Packages,
  immich-go,
  rustPlatform,
  desktopToDarwinBundle,
}:
let
  version = "1.7.0";
  src = fetchFromGitHub {
    owner = "shitan198u";
    repo = "immich-go-gui";
    tag = "v${version}";
    hash = "sha256-KY2BLK3POfS7h65g82AbPau+itZF/JwCjV19bx3lTxQ=";
  };
  alacritty-pty = python3Packages.buildPythonPackage (finalAttrs: {
    pname = "alacritty-pty";
    version = "0.1.0"; # from crates/alacritty_pty/pyproject.toml
    pyproject = true;
    inherit src;
    sourceRoot = "${finalAttrs.src.name}/crates/alacritty_pty";

    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (finalAttrs)
        pname
        version
        src
        sourceRoot
        ;
      hash = "sha256-zzo5VXn73MKrFB/DXnDUEpXjNAGww4txqggN9rIv5ZQ=";
    };

    nativeBuildInputs = [
      rustPlatform.cargoSetupHook
      rustPlatform.maturinBuildHook
    ];

    pythonImportsCheck = [ "alacritty_pty" ];
  });
in
python3Packages.buildPythonApplication {
  pname = "immich-go-gui";
  inherit src version;
  pyproject = false;

  postPatch = ''
    # The app only looks for immich-go in its own download directory, never in PATH
    substituteInPlace core/binary_manager.py \
      --replace-fail 'legacy = os.path.join(base_dir, binary_filename)' 'legacy = "${lib.getExe immich-go}"'
    substituteInPlace packaging/linux/immich-go-gui.desktop \
      --replace-fail /opt/immich-go-gui/Immich-Go-GUI immich-go-gui
    # app.py has no shebang, which the Python wrapper hook needs
    sed -i '1i #!/usr/bin/env python3' app.py
  '';

  nativeBuildInputs = [
    qt6.wrapQtAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  buildInputs = [
    qt6.qtbase
    qt6.qtsvg
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ qt6.qtwayland ];

  dependencies = [
    alacritty-pty
  ]
  ++ (with python3Packages; [
    idna
    keyring
    packaging
    psutil
    pyside6
    requests
    tomli-w
    urllib3
    watchdog
  ]);

  installPhase = ''
    runHook preInstall

    install -Dm755 app.py $out/bin/immich-go-gui
    mkdir -p $out/${python3Packages.python.sitePackages}
    cp -r core gui assets theme.py immich-go-gui.png $out/${python3Packages.python.sitePackages}
    install -Dm644 packaging/linux/immich-go-gui.desktop -t $out/share/applications
    install -Dm644 immich-go-gui.png -t $out/share/icons/hicolor/512x512/apps

    runHook postInstall
  '';

  dontWrapQtApps = true;
  preFixup = ''
    makeWrapperArgs+=("''${qtWrapperArgs[@]}")
  '';

  meta = {
    description = "Desktop GUI for immich-go bulk media operations";
    homepage = "https://github.com/shitan198u/immich-go-gui";
    changelog = "https://github.com/shitan198u/immich-go-gui/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dshatz ];
    mainProgram = "immich-go-gui";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
