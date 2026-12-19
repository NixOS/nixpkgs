{
  lib,
  buildDartApplication,
  fetchFromGitHub,
  versionCheckHook,
  dartUpdateScript,
  nix-update-script,
}:
buildDartApplication (finalAttrs: {
  pname = "mono_repo";
  version = "6.6.3";

  # Fetch the whole monorepo
  src = fetchFromGitHub {
    owner = "google";
    repo = "mono_repo.dart";
    tag = "mono_repo-v${finalAttrs.version}";
    hash = "sha256-2/YJ2S3I9K5Xzje787HdJ/KxfbiBEGKU8feuHnOizn8=";
  };

  sourceRoot = "${finalAttrs.src.name}/mono_repo";

  dartEntryPoints = {
    "bin/mono_repo" = "bin/mono_repo.dart";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  doInstallCheck = true;

  passthru.updateScript = dartUpdateScript {
    updater = nix-update-script {
      extraArgs = [
        "--version-regex"
        ''${finalAttrs.pname}-v([0-9.]+(:?\\+[0-9]+)?)''
      ];
    };
  };

  meta = {
    mainProgram = "mono_repo";
    homepage = "https://dart.dev/tools/mono_repo";
    description = "CLI tools to make it easier to manage a single source repository containing multiple Dart packages";
    changelog = "https://pub.dev/packages/mono_repo/changelog#${
      lib.replaceString "." "" finalAttrs.version
    }";
    license = lib.licenses.bsd3;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "google" finalAttrs.version;
    maintainers = with lib.maintainers; [ KristijanZic ];
  };
})
