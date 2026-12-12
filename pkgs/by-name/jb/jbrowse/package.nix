{
  lib,
  fetchurl,
  appimageTools,
  nix-update-script,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "jbrowse";
  version = "4.3.0";

  src = fetchurl {
    url = "https://github.com/GMOD/jbrowse-components/releases/download/v${finalAttrs.version}/jbrowse-desktop-v${finalAttrs.version}-linux.AppImage";
    hash = "sha256-8d/nF2e92BLYzlw7MfLon+dWZnwnoIFCLy+gTGA1E14=";
  };

  extraInstallCommands = ''
    mv $out/bin/jbrowse $out/bin/jbrowse-desktop
    install -m 444 -D ${finalAttrs.contents}/jbrowse-desktop.desktop $out/share/applications/jbrowse-desktop.desktop
    install -m 444 -D ${finalAttrs.contents}/jbrowse-desktop.png \
      $out/share/icons/hicolor/256x256/apps/jbrowse-desktop.png
    substituteInPlace $out/share/applications/jbrowse-desktop.desktop \
      --replace-fail 'Exec=AppRun %U' 'Exec=jbrowse-desktop %U' \
      --replace-fail 'MimeType=application/x-jbrowse;' 'MimeType=application/x-jbrowse;x-scheme-handler/jbrowse;'
  '';

  # upstream tags many 5.0 betas, which crowd out the releases.atom feed
  # nix-update reads by default; query the releases API instead
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--use-github-releases" ];
  };

  meta = {
    description = "Next-generation genome browser";
    mainProgram = "jbrowse-desktop";
    homepage = "https://jbrowse.org/jb2/";
    changelog = "https://github.com/GMOD/jbrowse-components/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.mimame ];
    platforms = [ "x86_64-linux" ];
  };
})
