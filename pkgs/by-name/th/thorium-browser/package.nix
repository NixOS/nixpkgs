{
  lib,
  appimageTools,
  fetchurl,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "thorium-browser";
  version = "158.0.8127.41";

  src = fetchurl {
    url = "https://github.com/gz83/thorium/releases/download/M${finalAttrs.version}/Thorium_Browser_${finalAttrs.version}_AVX2.AppImage";
    hash = "sha256-Nw0+VAVpwKPvZ6Popm8/GgYl93WCwu+yWqUYDGYThhU=";
  };

  extraInstallCommands = ''
    desktop=$(find ${finalAttrs.contents} -maxdepth 1 -name '*.desktop' | head -1)
    install -Dm444 "$desktop" $out/share/applications/thorium-browser.desktop
    sed -i -E 's|^Exec=[^ ]+|Exec=thorium-browser|' $out/share/applications/thorium-browser.desktop
    if [ -d ${finalAttrs.contents}/usr/share/icons ]; then
      mkdir -p $out/share
      cp -r ${finalAttrs.contents}/usr/share/icons $out/share/
    fi
  '';

  meta = {
    description = "Thorium web browser (Chromium fork, AVX2 AppImage build)";
    homepage = "https://thorium.rocks/";
    license = lib.licenses.bsd3;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "thorium-browser";
  };
})
