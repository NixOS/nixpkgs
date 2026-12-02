{
  lib,
  buildDartApplication,
  fetchFromGitHub,
  dartUpdateScript,
  gitUpdater,
}:

buildDartApplication rec {
  pname = "protoc-gen-dart";
  version = "25.1.0";

  src = fetchFromGitHub {
    owner = "google";
    repo = "protobuf.dart";
    tag = "protoc_plugin-v${version}";
    hash = "sha256-2U7tFSTSlenq7SmAZlQX5ZCEDBUBM+yHI7r7hqFMk+k=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  preBuild = ''
    pushd protoc_plugin
  '';

  postInstall = ''
    popd
  '';

  passthru.updateScript = dartUpdateScript {
    updater = gitUpdater { rev-prefix = "protoc_plugin-v"; };
  };

  meta = {
    description = "Protobuf plugin for generating Dart code";
    mainProgram = "protoc-gen-dart";
    homepage = "https://pub.dev/packages/protoc_plugin";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ lelgenio ];
  };
}
