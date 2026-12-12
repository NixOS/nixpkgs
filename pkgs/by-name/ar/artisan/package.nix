{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  python3,
  makeWrapper,
  qt6,
  installShellFiles,
}:

let
  pythonEnv = python3.withPackages (
    ps: with ps; [
      aiohttp
      aiohttp-jinja2
      aiohttp-retry
      arabic-reshaper
      babel
      bleak
      colorspacious
      cryptography
      distro
      jinja2
      jmespath
      keyring
      lxml
      matplotlib
      numpy
      openpyxl
      packaging
      paho-mqtt
      persist-queue
      phidget22
      pillow
      portalocker
      prettytable
      protobuf
      psutil
      pydantic
      pyfulgur
      pymodbus
      pyqt6
      pyserial
      python-bidi
      python-dateutil
      python-snap7
      python-statemachine
      pyusb
      qrcode
      requests
      requests-file
      scipy
      unidecode
      websockets
      wquantiles
      xlrd
      yoctopuce
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "artisan";
  version = "5.0.0";

  src = fetchFromGitHub {
    owner = "artisan-roaster-scope";
    repo = "artisan";
    tag = "v${finalAttrs.version}";
    hash = "sha256-R57SqUBTLWmAnqAVcR+vgnV3Xl0ZIGCrtQ+UnthyMso=";
  };

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    pythonEnv
    qt6.qtbase
    qt6.qtsvg
    qt6.qtwayland
  ];

  strictDeps = true;
  __structuredAttrs = true;

  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/artisan
    cp -r src/{artisan.py,artisanlib,help,includes,plus,proto,translations,uic} $out/share/artisan/

    install -Dm444 src/debian/usr/share/applications/org.artisan_scope.artisan.desktop -t $out/share/applications
    install -Dm444 src/debian/usr/share/metainfo/org.artisan_scope.artisan.metainfo.xml -t $out/share/metainfo
    install -Dm444 src/artisan.png -t $out/share/pixmaps
    install -Dm444 src/artisan.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm444 src/artisan-*.xml -t $out/share/mime/packages
    installManPage src/debian/usr/share/man/man1/artisan.1

    makeWrapper ${pythonEnv.interpreter} $out/bin/artisan \
      --add-flags "$out/share/artisan/artisan.py" \
      "''${qtWrapperArgs[@]}"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=v([\\d.]+)$" ];
  };

  meta = {
    description = "Visual scope for coffee roasters";
    homepage = "https://artisan-scope.org/";
    changelog = "https://github.com/artisan-roaster-scope/artisan/releases/tag/v${finalAttrs.version}";
    downloadPage = "https://github.com/artisan-roaster-scope/artisan/releases";
    license = lib.licenses.gpl3Only;
    mainProgram = "artisan";
    maintainers = with lib.maintainers; [ bohreromir ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
