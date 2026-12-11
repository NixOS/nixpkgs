{
  lib,
  appimageTools,
  fetchurl,
<<<<<<< HEAD
<<<<<<< HEAD
  version ? "0.9.22.0",
  hash ? "sha256-hQLyYRY3czwGBRszRsYuueOZfCd6j7PinYlbXQRb0Ho=",
=======
<<<<<<< HEAD
  version ? "0.9.22.0",
  hash ? "sha256-hQLyYRY3czwGBRszRsYuueOZfCd6j7PinYlbXQRb0Ho=",
=======
  version ? "0.10.1.0",
  hash ? "sha256-4eDMt9vWAVnH9TTL+qsPfh7mgaaf0D6opaxSZ9iRN0Y=",
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version ? "0.10.1.0",
  hash ? "sha256-4eDMt9vWAVnH9TTL+qsPfh7mgaaf0D6opaxSZ9iRN0Y=",
=======
  version ? "0.9.22.0",
  hash ? "sha256-hQLyYRY3czwGBRszRsYuueOZfCd6j7PinYlbXQRb0Ho=",
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
