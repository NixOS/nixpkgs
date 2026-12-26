{
  lib,
  flutter347,
  fetchFromGitHub,
  dartUpdateScript,
  gitUpdater,
}:

flutter347.buildFlutterApplication (finalAttrs: {
  pname = "butterfly";
  version = "2.6.3";

  src = fetchFromGitHub {
    owner = "LinwoodDev";
    repo = "Butterfly";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wA2x3WB9XXWDgiuCOBPWawRBsAPdZzJhFVvGXxeibAM=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  sourceRoot = "${finalAttrs.src.name}/app";

  gitHashes = lib.importJSON ./git-hashes.json;

  postInstall = ''
    cp -r linux/debian/usr/share $out/share
  '';

  passthru.updateScript = dartUpdateScript {
    updater = gitUpdater {
      ignoredVersions = ".*(rc|beta).*";
      rev-prefix = "v";
    };
  };

  meta = {
    description = "Note taking app where your ideas come first";
    homepage = "https://github.com/LinwoodDev/Butterfly";
    mainProgram = "butterfly";
    license =
      with lib.licenses;
      AND [
        agpl3Only
        cc-by-sa-40
        asl20
      ];
    maintainers = [ ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
