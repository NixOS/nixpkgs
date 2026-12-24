{
  appimageTools,
  fetchurl,
  lib,
  makeWrapper,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "cubelify";
  version = "1.25.15";

  src = fetchurl {
    url = "https://storage.cubelify.com/overlay/v1/Cubelify%20Overlay-${finalAttrs.version}.AppImage";
    hash = "sha512-Xe4OOXfsP+pnVRLcB+RQLg+rwhKsXr08pXr2+b/yzWL8bbUEfo8Ow5CwLRoRIudFJB3CBCnt/W9E3SkquqLUBg==";
  };

  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands = ''
    wrapProgram $out/bin/cubelify \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
    install -Dm444 ${finalAttrs.contents}/cubelify-overlay.desktop -t $out/share/applications/
    install -Dm444 ${finalAttrs.contents}/cubelify-overlay.png -t $out/share/icons
    substituteInPlace $out/share/applications/cubelify-overlay.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=cubelify'
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Powerful and feature-rich Hypixel anti-sniping stats overlay";
    homepage = "https://cubelify.com/";
    license = lib.licenses.unfree;
    mainProgram = "cubelify";
    maintainers = with lib.maintainers; [ yunfachi ];
    platforms = [ "x86_64-linux" ];
  };
})
