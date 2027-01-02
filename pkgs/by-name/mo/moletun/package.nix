{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  makeShellWrapper,
  webkitgtk_4_1,
  gtk3,
  libsoup_3,
  glib,
  glib-networking,
  cairo,
  pango,
  gdk-pixbuf,
  openssl,
  libayatana-appindicator,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "moletun";
  version = "2.3.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://dl.anyfq.com/mole/releases/v${finalAttrs.version}/MoleTun_${finalAttrs.version}_amd64.deb";
    hash = "sha256-fs59IdgwsQC73C45wkvxmnD9UHBVB5Z4MFD1NvSL5Kc=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
    makeShellWrapper
  ];

  buildInputs = [
    webkitgtk_4_1
    gtk3
    libsoup_3
    glib
    glib-networking
    cairo
    pango
    gdk-pixbuf
    openssl
    libayatana-appindicator
  ];

  # The tray icon is loaded with dlopen, so it has to be in the RPATH.
  runtimeDependencies = [ libayatana-appindicator ];

  dontWrapGApps = true;

  unpackPhase = "dpkg-deb -x $src .";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec $out/share
    install -m755 usr/bin/mole $out/libexec/mole
    cp -r usr/share/icons $out/share/
    runHook postInstall
  '';

  postFixup = ''
    mkdir -p $out/bin $out/share/applications
    cat > $out/libexec/moletun-launch <<EOF
    #!/bin/sh
    if [ -x /run/wrappers/bin/moletun-core ]; then
      exec /run/wrappers/bin/moletun-core "\$@"
    else
      exec $out/libexec/mole "\$@"
    fi
    EOF
    chmod +x $out/libexec/moletun-launch
    makeShellWrapper $out/libexec/moletun-launch $out/bin/moletun "''${gappsWrapperArgs[@]}"
    cat > $out/share/applications/MoleTun.desktop <<EOF
    [Desktop Entry]
    Name=MoleTun
    Comment=Play LAN games with friends over the internet
    Exec=$out/bin/moletun %u
    Icon=mole
    Terminal=false
    Type=Application
    Categories=Game;Network;
    MimeType=x-scheme-handler/mole;
    EOF
  '';

  meta = {
    description = "Play LAN games with friends over the internet";
    homepage = "https://moletun.com/";
    downloadPage = "https://moletun.com/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "moletun";
  };
})
