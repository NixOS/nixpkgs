{
  alsa-lib,
  at-spi2-atk,
  autoPatchelfHook,
  cairo,
  cups,
  dbus,
  desktop-file-utils,
  expat,
  fetchurl,
  gdk-pixbuf,
  gtk3,
  gvfs,
  hicolor-icon-theme,
  lib,
  libdrm,
  libglvnd,
  libnotify,
  libxkbcommon,
  libgbm,
  libGL,
  nspr,
  nss,
  openssl,
  pango,
  rpmextract,
  stdenv,
  systemdLibs,
  trash-cli,
  vulkan-loader,
  wrapGAppsHook3,
  xdg-utils,
  libxtst,
  libxrandr,
  libxfixes,
  libxext,
  libxdamage,
  libxcomposite,
  libx11,
  libxcb,
}:
stdenv.mkDerivation rec {
  pname = "plasticity";
  version = "26.2.13";

  src = fetchurl {
    url = "https://github.com/nkallen/plasticity/releases/download/v${version}/Plasticity-${version}-1.x86_64.rpm";
    hash = "sha256-v2DKU6XOpjZUz3oiNjBtLI97UpmNApOVnIpDVD6abdU=";
  };

  passthru.updateScript = ./update.sh;

  nativeBuildInputs = [
    wrapGAppsHook3
    autoPatchelfHook
    rpmextract
    libgbm
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    cairo
    cups
    dbus
    desktop-file-utils
    expat
    gdk-pixbuf
    gtk3
    gvfs
    hicolor-icon-theme
    libdrm
    libnotify
    libxkbcommon
    nspr
    nss
    openssl
    pango
    (lib.getLib stdenv.cc.cc)
    trash-cli
    xdg-utils
  ];

  runtimeDependencies = [
    systemdLibs
    libglvnd
    vulkan-loader # may help with nvidia users
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxtst
  ];

  dontUnpack = true;
  dontAutoPatchelf = true;
  dontStrip = true;

  # can't find anything on the internet about these files, no clue what they do
  autoPatchelfIgnoreMissingDeps = [
    "ACCAMERA.tx"
    "AcMPolygonObj15.tx"
    "ATEXT.tx"
    "ISM.tx"
    "RText.tx"
    "SCENEOE.tx"
    "TD_DbEntities.tx"
    "TD_DbIO.tx"
    "WipeOut.tx"
  ];

  installPhase = ''
    runHook preInstall

    mkdir $out
    cd $out
    rpmextract $src
    mv $out/usr/* $out
    rm -r $out/usr
    rm -r $out/lib/.build-id

    runHook postInstall
  '';

  preFixup = ''
    patchelf --add-needed libGL.so.1 \
      --set-rpath "${
        lib.makeLibraryPath [
          libGL
        ]
      }" \
      $out/bin/Plasticity

    rm "$out/lib/Plasticity/libvulkan.so.1"
    ln -s -t "$out/lib/Plasticity" "${lib.getLib vulkan-loader}/lib/libvulkan.so.1"

    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libglvnd
          (lib.getLib stdenv.cc.cc)
        ]
      }:$out/lib/Plasticity/resources/app.asar.unpacked/.webpack/renderer"
    )
  '';

  postFixup = ''
    # pk.node appears to verify its own on-disk integrity at startup; modifying
    # it with patchelf causes the renderer to crash with SIGSEGV (exit code 139).
    mv "$out/lib/Plasticity/resources/app.asar.unpacked/.webpack/renderer/pk.node" "$TMPDIR/pk.node"
    autoPatchelf -- "$out"
    mv "$TMPDIR/pk.node" "$out/lib/Plasticity/resources/app.asar.unpacked/.webpack/renderer/pk.node"
  '';

  meta = {
    description = "CAD for artists";
    homepage = "https://www.plasticity.xyz";
    license = lib.licenses.unfree;
    mainProgram = "Plasticity";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      imadnyc
      bearfm
    ];
    platforms = [ "x86_64-linux" ];
  };
}
