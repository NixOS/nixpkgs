{
  lib,
  fetchurl,
  appimageTools,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "Vial";
  version = "0.7.5";

  src = fetchurl {
    url = "https://github.com/vial-kb/vial-gui/releases/download/v${finalAttrs.version}/Vial-v${finalAttrs.version}-x86_64.AppImage";
    hash = "sha256-sN8i/MOPhaLZ4iJNKz/MdpRIGTZVV/G5qD7o+ID8dAM=";
  };

  extraInstallCommands = ''
    install -m 444 -D ${finalAttrs.contents}/Vial.desktop -t $out/share/applications
    cp -r ${finalAttrs.contents}/usr/share/icons $out/share

    mkdir -p $out/etc/udev/rules.d/
    # https://get.vial.today/manual/linux-udev.html#universal-vial-udev-rule
    echo 'KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{serial}=="*vial:f64c2b3c*", MODE="0600", TAG+="uaccess", TAG+="udev-acl"' > $out/etc/udev/rules.d/59-vial.rules
  '';

  meta = {
    description = "Open-source GUI and QMK fork for configuring your keyboard in real time";
    homepage = "https://get.vial.today";
    license = lib.licenses.gpl2Plus;
    mainProgram = "Vial";
    maintainers = with lib.maintainers; [ tallesCoelho ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
