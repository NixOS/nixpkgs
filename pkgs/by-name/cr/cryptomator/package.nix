{
  fetchFromGitHub,
  fuse3,
  glib,
  zulu27,
  lib,
  libayatana-appindicator,
  makeShellWrapper,
  maven,
  wrapGAppsHook3,
  nix-update-script,
  freetype,
}:

let
  jdk = zulu27.override { enableJavaFX = true; };
in
maven.buildMavenPackage (finalAttrs: {
  pname = "cryptomator";
  version = "1.20.0";

  src = fetchFromGitHub {
    owner = "cryptomator";
    repo = "cryptomator";
    tag = finalAttrs.version;
    hash = "sha256-swFAPTT4kjLTZ63noSu2CeEtMLaaEz3IgqqzM2bikc4=";
  };

  mvnJdk = jdk;
  mvnParameters = "-Dmaven.test.skip=true -Plinux-x86_64";
  mvnHash = "sha256-wDkGKkTgodH+jKO07M3C2bpuRsCUAB6p3ci1mRxbeVU=";

  nativeBuildInputs = [
    jdk
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    fuse3
    glib
    jdk
    libayatana-appindicator
    freetype
  ];

  # This is based on the instructions in https://github.com/cryptomator/cryptomator/blob/develop/dist/linux/appimage/build.sh
  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin/ $out/share/cryptomator/mods/

    cp target/mods/* target/cryptomator-*.jar $out/share/cryptomator/mods/

    # install desktop entry and icons
    cp -r ${finalAttrs.src}/dist/linux/appimage/resources/AppDir/usr/* $out/
    # The directory is read only when copied, enable read to install additional files
    chmod +w -R $out/
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator256.png $out/share/icons/hicolor/256x256/apps/org.cryptomator.Cryptomator.png
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator512.png $out/share/icons/hicolor/512x512/apps/org.cryptomator.Cryptomator.png
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator.svg $out/share/icons/hicolor/scalable/apps/org.cryptomator.Cryptomator.svg
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator.tray-unlocked.svg $out/share/icons/hicolor/scalable/apps/org.cryptomator.Cryptomator.tray-unlocked.svg
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator.tray.svg $out/share/icons/hicolor/scalable/apps/org.cryptomator.Cryptomator.tray.svg
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator.tray-unlocked.svg $out/share/icons/hicolor/symbolic/apps/org.cryptomator.Cryptomator.tray-unlocked-symbolic.svg
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator.tray.svg $out/share/icons/hicolor/symbolic/apps/org.cryptomator.Cryptomator.tray-symbolic.svg
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator.desktop $out/share/applications/org.cryptomator.Cryptomator.desktop
    cp ${finalAttrs.src}/dist/linux/common/org.cryptomator.Cryptomator.metainfo.xml $out/share/metainfo/org.cryptomator.Cryptomator.metainfo.xml
    cp ${finalAttrs.src}/dist/linux/common/application-vnd.cryptomator.vault.xml $out/share/mime/packages/application-vnd.cryptomator.vault.xml
    cp ${finalAttrs.src}/dist/linux/common/application-vnd.cryptomator.encrypted.xml $out/share/mime/packages/application-vnd.cryptomator.encrypted.xml

    runHook postInstall
  '';

  dontWrapGApps = true;

  preFixup = ''
    makeShellWrapper ${jdk}/bin/java $out/bin/cryptomator \
      "''${gappsWrapperArgs[@]}" \
      --add-flags "--enable-preview" \
      --add-flags "--enable-native-access=javafx.graphics,org.cryptomator.frontend.fuse,org.cryptomator.jfuse.linux.amd64,org.purejava.appindicator" \
      --add-flags "--module-path '$out/share/cryptomator/mods'" \
      --add-flags "-Dfile.encoding='utf-8'" \
      --add-flags "-Dcryptomator.adminConfigPath='/etc/cryptomator/config.properties'" \
      --add-flags "-Dcryptomator.logDir='@{userhome}/.local/share/Cryptomator/logs'" \
      --add-flags "-Dcryptomator.pluginDir='@{userhome}/.local/share/Cryptomator/plugins'" \
      --add-flags "-Dcryptomator.settingsPath='@{userhome}/.config/Cryptomator/settings.json:@{userhome}/.Cryptomator/settings.json'" \
      --add-flags "-Dcryptomator.p12Path='@{userhome}/.config/Cryptomator/key.p12'" \
      --add-flags "-Dcryptomator.ipcSocketPath='@{userhome}/.config/Cryptomator/ipc.socket'" \
      --add-flags "-Dcryptomator.mountPointsDir='@{userhome}/.local/share/Cryptomator/mnt'" \
      --add-flags "-Dcryptomator.showTrayIcon=true" \
      --add-flags "-Dcryptomator.buildNumber='nix'" \
      --add-flags "-Dcryptomator.appVersion='${finalAttrs.version}'" \
      --add-flags "-Djava.net.useSystemProxies=true" \
      --add-flags "-Xss5m" \
      --add-flags "-XX:-UseBASE64Intrinsics" \
      --add-flags "-Xmx256m" \
      --add-flags "-Dcryptomator.disableUpdateCheck=true" \
      --add-flags "-Dcryptomator.integrationsLinux.trayIconsDir='$out/share/icons/hicolor/symbolic/apps'" \
      --add-flags "-Dcryptomator.integrationsLinux.autoStartCmd='cryptomator'" \
      --add-flags "-Dcryptomator.networking.truststore.p12Path='/etc/cryptomator/certs.p12'" \
      --add-flags "-Dcryptomator.hub.enableTrustOnFirstUse=true" \
      --add-flags "--module org.cryptomator.desktop/org.cryptomator.launcher.Cryptomator" \
      --prefix PATH : "${
        lib.makeBinPath [
          jdk
          glib
        ]
      }" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          fuse3
          libayatana-appindicator
          freetype
        ]
      }" \
      --set JAVA_HOME "${jdk.home}"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Free client-side encryption for your cloud files";
    homepage = "https://cryptomator.org";
    changelog = "https://github.com/cryptomator/cryptomator/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    mainProgram = "cryptomator";
    maintainers = with lib.maintainers; [
      bachp
      gepbird
    ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # deps
    ];
  };
})
