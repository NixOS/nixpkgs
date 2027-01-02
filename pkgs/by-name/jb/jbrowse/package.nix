{
  lib,
  fetchurl,
  appimageTools,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "jbrowse";
  version = "4.3.1";
  src = fetchurl {
    url = "https://github.com/GMOD/jbrowse-components/releases/download/v${finalAttrs.version}/jbrowse-desktop-v${finalAttrs.version}-linux.AppImage";
    sha256 = "sha256-MEdPC498zJpy61hPwlEi+5/+ZNzF8dndcq+H5lnuzzs=";
  };

  unshareIpc = false;

  extraInstallCommands = ''
    mv $out/bin/jbrowse $out/bin/jbrowse-desktop
    install -m 444 -D ${finalAttrs.contents}/jbrowse-desktop.desktop $out/share/applications/jbrowse-desktop.desktop
    install -m 444 -D ${finalAttrs.contents}/jbrowse-desktop.png \
       $out/share/icons/hicolor/512x512/apps/jbrowse-desktop.png
    substituteInPlace $out/share/applications/jbrowse-desktop.desktop \
      --replace 'Exec=AppRun --no-sandbox' 'Exec=jbrowse-desktop'
  '';

  meta = {
    description = "Next-generation genome browser";
    mainProgram = "jbrowse-desktop";
    homepage = "https://jbrowse.org/jb2/";
    license = lib.licenses.asl20;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
  };
})
