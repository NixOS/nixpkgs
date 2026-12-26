{
  autoPatchelfHook,
  dpkg,
  gtk3,
  libayatana-appindicator,
  libsoup_3,
  meta,
  pname,
  src,
  stdenv,
  udev,
  version,
  webkitgtk_4_1,
  wrapGAppsHook3,
  ...
}:
stdenv.mkDerivation {
  inherit
    pname
    version
    src
    meta
    ;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    libsoup_3
    udev
    webkitgtk_4_1
  ];

  installPhase = ''
    runHook preInstall

    cp -r usr $out
    substituteInPlace $out/share/applications/Keymapp.desktop \
      --replace-fail "Categories=" "Categories=Settings;HardwareSettings;"

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(--set-default '__NV_PRIME_RENDER_OFFLOAD' 1)
  '';

  runtimeDependencies = [
    libayatana-appindicator
  ];
}
