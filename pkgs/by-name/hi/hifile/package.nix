{
  lib,
  appimageTools,
  fetchurl,
  version ? "0.10.1.0",
  hash ? "sha256-4eDMt9vWAVnH9TTL+qsPfh7mgaaf0D6opaxSZ9iRN0Y=",
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "hifile";
  inherit version;

  src = fetchurl {
    url = "https://www.hifile.app/files/HiFile-${finalAttrs.version}.AppImage";
    inherit hash;
  };

  extraInstallCommands = ''
    install -m 444 -D ${finalAttrs.contents}/HiFile.desktop $out/share/applications/HiFile.desktop
    install -m 444 -D ${finalAttrs.contents}/HiFile.png $out/share/icons/hicolor/256x256/apps/HiFile.png
    substituteInPlace $out/share/applications/HiFile.desktop \
      --replace-fail 'Exec=HiFile' 'Exec=hifile'
    echo "StartupWMClass=app.hifile.www.HiFile" >> $out/share/applications/HiFile.desktop
  '';

  extraPkgs = pkgs: [ pkgs.libgpg-error ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Dual-pane graphical file manager";
    longDescription = ''
      HiFile is the next evolution of file managers. Its mission is to increase your productivity whenever you work with files or folders. It aims to be better in every way - more convenient, more versatile, more efficient, more elegant, more customizable, and more fun.
    '';
    homepage = "https://www.hifile.app/";
    downloadPage = "https://www.hifile.app/download";
    changelog = "https://www.hifile.app/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ ymstnt ];
    mainProgram = "hifile";
    platforms = [ "x86_64-linux" ];
  };
})
