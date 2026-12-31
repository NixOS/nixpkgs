{
  lib,
  fetchurl,
  lndir,
  appimageTools,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "blodo";
  version = "0.3.0";

  src = fetchurl {
    url = "https://github.com/sogik/blodo/releases/download/v${finalAttrs.version}/Blodo-x86_64.AppImage";
    name = "Blodo-${finalAttrs.version}-x86_64.AppImage";
    sha256 = "562f034cba1792410887b7cbe9b3895b40094836a716873cde7580ff1619b349";
  };

  passthru = {
    inherit (finalAttrs) src;
  };

  extraInstallCommands = ''
    mkdir -p $out/share/applications
    install -Dm644 ${finalAttrs.contents}/blodo.desktop $out/share/applications/blodo.desktop
    sed -i '/X-AppImage/d' $out/share/applications/blodo.desktop
    "${lndir}/bin/lndir" -silent "${finalAttrs.contents}/usr/share/icons" "$out/share/icons"
  '';

  meta = {
    description = "Look at your files, find them and move them around";
    homepage = "https://github.com/sogik/blodo";
    changelog = "https://github.com/sogik/blodo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "blodo";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
