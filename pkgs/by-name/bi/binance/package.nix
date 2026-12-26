{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  writeShellApplication,
  curl,
  gnused,
  common-updater-scripts,
  electron,
  glib,
  libsecret,
  procps,
  xdg-utils,
  # Binance disables hardware acceleration by default, which can prevent
  # hidden Electron windows from emitting ready-to-show on native Wayland.
  # See https://github.com/electron/electron/issues/48859
  commandLineArgs ? "--ozone-platform=x11",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "binance";
  version = "2.6.1";

  src = fetchurl {
    url = "https://download.binance.com/desktop/linux/production/binance-${finalAttrs.version}-amd64-linux.deb";
    hash = "sha256-dYDJBKSGe4QPS9xDu+R/IDoUiJPpaaF0XhGjLM4ctK0=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    glib
    libsecret
  ];

  strictDeps = true;
  __structuredAttrs = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/binance
    cp -r opt/Binance/resources/app.asar opt/Binance/resources/app.asar.unpacked $out/share/binance/
    cp -r usr/share/* $out/share/

    substituteInPlace "$out/share/applications/binance.desktop" \
      --replace-fail "/opt/Binance/binance" "$out/bin/binance"

    makeWrapper "${lib.getExe electron}" "$out/bin/binance" \
      --add-flags "$out/share/binance/app.asar" \
      --suffix PATH : "${
        lib.makeBinPath [
          # Used at runtime for periodic resource monitoring
          procps
          xdg-utils
        ]
      }" \
      --add-flags ${lib.escapeShellArg commandLineArgs} \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1

    runHook postInstall
  '';

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-binance";
    runtimeInputs = [
      curl
      gnused
      common-updater-scripts
    ];
    text = ''
      yml=$(curl -fsSL https://ftp.binance.com/electron-desktop/linux/production/latest-linux.yml)
      version=$(sed -n '/^version:/{s/^version:[[:space:]]*//;s/[[:space:]]*$//;p;q;}' <<< "$yml")
      if [[ -z "$version" ]]; then
        echo "Could not determine latest Binance version" >&2
        exit 1
      fi
      update-source-version "''${UPDATE_NIX_ATTR_PATH:-binance}" "$version"
    '';
  });

  meta = {
    description = "Binance desktop application";
    homepage = "https://www.binance.com/";
    mainProgram = "binance";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ Ruixi-rebirth ];
    platforms = [ "x86_64-linux" ];
  };
})
