{
  lib,
  appimageTools,
  fetchurl,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "hiddify-app";
  version = "5.9.15";

  src = fetchurl {
    url = "https://github.com/hiddify/hiddify-app/releases/download/v${finalAttrs.version}/Hiddify-Linux-x64.AppImage";
    hash = "sha256-B+ZWXoR5pnicpkVpJKkc6IbnFn+Dhk8LogvDKOm25Ms=";
  };

  extraPkgs =
    p: with p; [
      libepoxy
      libayatana-appindicator
      curl
      zstd
    ];

  extraInstallCommands = ''
    install -Dm644 ${finalAttrs.contents}/hiddify.desktop $out/share/applications/hiddify-app.desktop
    sed -i -e 's|LD_LIBRARY_PATH=usr/lib hiddify|hiddify-app|g' $out/share/applications/hiddify-app.desktop
    if [ -d ${finalAttrs.contents}/usr/share/icons ]; then
      mkdir -p $out/share
      cp -r ${finalAttrs.contents}/usr/share/icons $out/share/
    fi
    if [ -d ${finalAttrs.contents}/usr/share/metainfo ]; then
      mkdir -p $out/share
      cp -r ${finalAttrs.contents}/usr/share/metainfo $out/share/
    fi
  '';

  meta = {
    description = "Proxy client for Hiddify";
    homepage = "https://hiddify.com/";
    license = lib.licenses.unfree; # GPL-3.0 with additional restrictions
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "hiddify-app";
  };
})
