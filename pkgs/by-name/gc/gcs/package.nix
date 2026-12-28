{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  libGL,
  libx11,
  makeWrapper,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "gcs";
  version = "5.63.0";

  src = fetchFromGitHub {
    owner = "richardwilkes";
    repo = "gcs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-j6L6OOw+QLWUwVkoU1LAF225jd9M8XNKQ92WZfCXm/U=";
  };

  vendorHash = "sha256-Hneg5/Map+r7F//yxGnwOdmZ1YW/QkqiXZAzR4I81XE=";

  # flags are based on https://github.com/richardwilkes/gcs/blob/master/build.sh
  flags = [ "-a" ];
  ldflags = [
    "-s"
    "-w"
    "-X github.com/richardwilkes/toolbox/v2/xos.AppVersion=${finalAttrs.version}"
  ];

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [ makeWrapper ];

  __darwinAllowLocalNetworking = true;

  checkFlags =
    let
      skippedTests = [
        # Scan the whole tree, including vendor/
        "TestGoSourcesHaveCopyrightHeader"
        "TestNoOrphanedGeneratedFiles"
        # Writes a stand-in hdiutil script with a /usr/bin/env shebang
        "TestExtractArchivesMountsDMG"
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        # FSEventStreamStart fails in the sandbox
        "TestLibrarySetPathAfterWatchFailsRestartsWatch"
        "TestLibrarySetPathWatchesAFolderHoldingAnotherLibrary"
        "TestLibraryWatchOutlivesTheWatchOfALibraryWithinIt"
        "TestLibraryWatchReportsPathsAsTheLibraryNamesThem"
        "TestRenameFolderMovesItsLibrariesAheadOfAWalk"
        "TestStopWatchesWithinReportsFoldersJustLetGoOf"
      ];
    in
    [ "-skip=^${lib.concatStringsSep "$|^" skippedTests}$" ];

  installPhase = ''
    runHook preInstall
    install -Dm755 $GOPATH/bin/gcs -t $out/bin
    runHook postInstall
  '';

  # upstream's packager (cmd/pack) builds GCS.app from ./gcs and packaging.yml
  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mv $out/bin/gcs gcs
    $GOPATH/bin/pack --release ${finalAttrs.version}
    mkdir -p $out/Applications
    mv GCS.app $out/Applications/
    makeWrapper $out/Applications/GCS.app/Contents/MacOS/gcs $out/bin/gcs
  '';

  # Loaded at runtime
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf $out/bin/gcs \
      --add-rpath ${
        lib.makeLibraryPath [
          libGL
          libx11
        ]
      }
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/richardwilkes/gcs/releases/tag/v${finalAttrs.version}";
    description = "Stand-alone, interactive, character sheet editor for the GURPS 4th Edition roleplaying game system";
    homepage = "https://gurpscharactersheet.com/";
    license = lib.licenses.mpl20;
    mainProgram = "gcs";
    maintainers = with lib.maintainers; [ tomasajt ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
