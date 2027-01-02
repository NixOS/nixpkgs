{
  lib,
  fetchFromGitHub,
  maven,
  makeWrapper,
  stripJavaArchivesHook,
  makeDesktopItem,
  copyDesktopItems,
  jre,
  jre_headless,
  versionCheckHook,
  withCli ? true,
  withGui ? false,
}:
let
  # The full JRE pulls in GTK and X11, which only the GUI needs.
  runtimeJre = if withGui then jre else jre_headless;
in
assert lib.assertMsg (
  withCli || withGui
) "verapdf: at least one of withCli and withGui must be enabled";
maven.buildMavenPackage (finalAttrs: {
  pname = "verapdf" + lib.optionalString (withGui && !withCli) "-gui";
  version = "1.30.4";

  mvnParameters = lib.escapeShellArgs [
    "--projects=!installer"
    # Pin the version ranges used by upstream to keep the dependencies reproducible
    "-Dverapdf.library.version=${finalAttrs.version}"
    "-Dverapdf.validation.version=${finalAttrs.version}"
    # Fix timestamps
    "-Dproject.build.outputTimestamp=1980-01-01T00:00:02Z"
    "-Dverapdf.timestamp=1980-01-01 00:00"
  ];

  src = fetchFromGitHub {
    owner = "veraPDF";
    repo = "veraPDF-apps";
    tag = "v${finalAttrs.version}";
    hash = "sha256-khNdy1hgxLH4Onehb0YBBk1hW5vLdkGuBLu7A7ZowCI=";
  };

  patches = [ ./stable-maven-plugins.patch ];

  mvnHash = "sha256-GbqpRNb5ufuP9x1MBte/J3yf818QYN/+q7yCfA7Ax9U=";

  nativeBuildInputs = [
    makeWrapper
    stripJavaArchivesHook
    copyDesktopItems
  ];

  installPhase = ''
    runHook preInstall

  ''
  + lib.optionalString withCli ''
    install -Dm644 cli/target/cli-*.jar $out/share/verapdf.jar
    makeWrapper ${lib.getExe runtimeJre} $out/bin/verapdf --add-flags "-jar $out/share/verapdf.jar"
  ''
  + lib.optionalString withGui ''
    install -Dm644 gui/target/gui-*.jar $out/share/verapdf-gui.jar
    makeWrapper ${lib.getExe runtimeJre} $out/bin/verapdf-gui --add-flags "-jar $out/share/verapdf-gui.jar"

    install -Dm644 gui/src/main/resources/org/verapdf/gui/images/icon.png $out/share/icons/hicolor/256x256/apps/verapdf.png
  ''
  + ''

    runHook postInstall
  '';

  desktopItems = lib.optionals withGui [
    (makeDesktopItem {
      name = "veraPDF";
      comment = finalAttrs.meta.description;
      desktopName = "veraPDF";
      genericName = "PDF/A Conformance Checker";
      exec = "verapdf-gui";
      icon = "verapdf";
      categories = [
        "Development"
        "Utility"
      ];
      keywords = [ "PDF" ];
      mimeTypes = [ "application/pdf" ];
    })
  ];

  # GUI has no --version flag
  doInstallCheck = withCli;

  nativeInstallCheckInputs = [ versionCheckHook ];

  # Upstream only reports the minor version, e.g. 1.30.0 for 1.30.4
  preVersionCheck = ''
    version=${lib.versions.majorMinor finalAttrs.version}.0
  '';

  meta = {
    changelog = "https://github.com/veraPDF/veraPDF-library/blob/${finalAttrs.src.tag}/RELEASENOTES.md";
    description = "Command line and GUI industry supported PDF/A and PDF/UA Validation";
    homepage = "https://github.com/veraPDF/veraPDF-apps";
    license = lib.licenses.OR [
      lib.licenses.gpl3Plus
      lib.licenses.mpl20
    ];
    maintainers = [
      lib.maintainers.mohe2015
      lib.maintainers.kilianar
    ];
    mainProgram = if withCli then "verapdf" else "verapdf-gui";
  };
})
