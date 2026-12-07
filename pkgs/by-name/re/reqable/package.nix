{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  fontconfig,
  atk,
  cairo,
  gdk-pixbuf,
  glib,
  gtk3,
  harfbuzz,
  libdbusmenu,
  libdbusmenu-gtk3,
  libepoxy,
  libgcrypt,
  libgpg-error,
  lz4,
  nspr,
  nss,
  pango,
  util-linux,
  xz,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "reqable";
  version = "3.3.17";

  src = fetchurl {
    url = "https://github.com/reqable/reqable-app/releases/download/${finalAttrs.version}/reqable-app-linux-x86_64.deb";
    hash = "sha256-XXoR7/LEqL4t4CxldDqNiQAXRXL/rXiwptRJ504t4Iw=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    atk
    cairo
    fontconfig
    gdk-pixbuf
    glib
    gtk3
    harfbuzz
    libdbusmenu
    libdbusmenu-gtk3
    libepoxy
    libgcrypt
    libgpg-error
    lz4
    nspr
    nss
    pango
    util-linux
    xz
  ];

  installPhase = ''
    runHook preInstall

    cp -r usr $out
    substituteInPlace $out/share/applications/reqable.desktop \
      --replace-fail "/usr/share/reqable/" ""

    # Dart AOT executables locate their snapshot through a trailer at the end of the file.
    # patchelf appends data after it, so save it here and restore it after patching.
    tail -c 16 $out/share/reqable/mcp-server > $NIX_BUILD_TOP/mcp-server-trailer

    runHook postInstall
  '';

  dontWrapGApps = true;

  dontAutoPatchelf = true;

  preFixup = ''
    makeWrapper $out/share/reqable/reqable $out/bin/reqable \
      --prefix LD_LIBRARY_PATH : $out/share/reqable/lib \
      ''${gappsWrapperArgs[@]}

    rm -r $out/share/pixmaps
  '';

  postFixup = ''
    autoPatchelf $out
    cat $NIX_BUILD_TOP/mcp-server-trailer >> $out/share/reqable/mcp-server
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Generation API debugging and testing one-stop solution";
    homepage = "https://reqable.com";
    downloadPage = "https://github.com/reqable/reqable-app/releases";
    changelog = "https://github.com/reqable/reqable-app/releases/tag/${finalAttrs.version}";
    mainProgram = "reqable";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ chillcicada ];
    platforms = [ "x86_64-linux" ];
  };
})
