{
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  nix-update-script,
  pkg-config,
  qt6,
  cld2,
  taglib,
  libmediainfo,
  libzen,
  libebur128,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ultrastar-manager";
  version = "2.4.0";

  src = fetchFromGitHub {
    owner = "UltraStar-Deluxe";
    repo = "UltraStar-Manager";
    tag = finalAttrs.version;
    hash = "sha256-cxQhTXNrMtrrIQ5rX4vzxxgS52X+QRsYAZlcT1ijz7Y=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    cld2
    taglib
    libmediainfo
    libzen
    libebur128
    qt6.qtbase
    qt6.qtmultimedia
  ];

  patches = [
    (replaceVars ./fix-build.patch {
      cld2 = lib.getDev cld2;
      taglib = lib.getDev taglib;
      inherit (finalAttrs) version;
    })
    ./writable-logs.patch
  ];

  postPatch = ''
    # Use packaged dependencies instead of the bundled headers and binaries.
    rm -rf lib include

    # Plugins and report styles live outside the executable's directory.
    sed -i "s|QCoreApplication::applicationDirPath()|QString(\"$out/lib/ultrastar-manager\")|g" \
      src/plugins/*.cpp src/plugins/*/*.cpp src/report/QUReportDialog.cpp
  '';

  qmakeFlags = [ "CONFIG+=release" ];

  preConfigure = ''
    # With strictDeps, qmake does not discover target Qt modules automatically.
    export QMAKEPATH="$QMAKEPATH:${lib.getDev qt6.qtmultimedia}"
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/lib/ultrastar-manager"
    cp -r bin/release/plugins src/styles "$out/lib/ultrastar-manager/"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p "$out/Applications"
    cp -r bin/release/UltraStar-Manager.app "$out/Applications/"
    ln -s "$out/Applications/UltraStar-Manager.app/Contents/MacOS/UltraStar-Manager" "$out/bin/UltraStar-Manager"
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    install -m755 bin/release/UltraStar-Manager "$out/bin/"
    install -Dm644 setup/unix/UltraStar-Manager.desktop "$out/share/applications/UltraStar-Manager.desktop"
    install -Dm644 setup/unix/UltraStar-Manager.png "$out/share/icons/hicolor/128x128/apps/UltraStar-Manager.png"
  ''
  + ''
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Ultrastar karaoke song manager";
    mainProgram = "UltraStar-Manager";
    homepage = "https://github.com/UltraStar-Deluxe/UltraStar-Manager";
    changelog = "https://github.com/UltraStar-Deluxe/UltraStar-Manager/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ ulysseszhan ];
    platforms = lib.platforms.unix;
  };
})
