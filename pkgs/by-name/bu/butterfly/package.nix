{
  lib,
  flutter350,
  fetchFromGitHub,
  runCommand,
  yq-go,
  _experimental-update-script-combinators,
  gitUpdater,
  dart,
  rustPlatform,
  stdenvNoCC,
  writeText,
}:

flutter350.buildFlutterApplication (finalAttrs: {
  pname = "butterfly";
  version = "2.6.4";

  src = fetchFromGitHub {
    owner = "LinwoodDev";
    repo = "Butterfly";
    tag = "v${finalAttrs.version}";
    hash = "sha256-V+XhfwXau1xisC4p6scjdDGmhhB19NNuLYjg1aMCrgI=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  sourceRoot = "${finalAttrs.src.name}/app";

  gitHashes = lib.importJSON ./git-hashes.json;

  customSourceBuilders.onenote_parser =
    { version, src, ... }:
    let
      rustDep = rustPlatform.buildRustPackage {
        pname = "onenote_parser-rs";
        inherit version src;

        sourceRoot = "${src.name}/${src.passthru.packageRoot}/rust";

        cargoHash = "sha256-yLkemSehLawUzYz559ZVGfD3P0lKXjWNGT5D46cbKME=";
      };
    in
    stdenvNoCC.mkDerivation {
      pname = "onenote_parser";
      inherit version src;
      inherit (src) passthru;

      setupHook = writeText "onenote_parser-setup-hook" ''
        onenoteParserFixupHook() {
          runtimeDependencies+=('${rustDep}')
        }

        preFixupHooks+=(onenoteParserFixupHook)
      '';

      postPatch = ''
        cp ${(writeText "build.dart" ''
          import 'package:hooks/hooks.dart';

          void main(List<String> args) async {
            await build(args, (input, output) async {});
          }
        '')} ${src.passthru.packageRoot}/hook/build.dart
      '';

      installPhase = ''
        runHook preInstall

        cp -r . $out

        runHook postInstall
      '';
    };

  postInstall = ''
    cp -r linux/debian/usr/share $out/share
  '';

  passthru = {
    pubspecSource =
      runCommand "pubspec.lock.json"
        {
          inherit (finalAttrs) src;
          strictDeps = true;
          __structuredAttrs = true;
          nativeBuildInputs = [ yq-go ];
        }
        ''
          yq eval --output-format=json --prettyPrint $src/app/pubspec.lock > "$out"
        '';
    updateScript = _experimental-update-script-combinators.sequence [
      (
        (gitUpdater {
          ignoredVersions = ".*(rc|beta).*";
          rev-prefix = "v";
        })
        // {
          supportedFeatures = [ ];
        }
      )
      (
        (_experimental-update-script-combinators.copyAttrOutputToFile "butterfly.pubspecSource" ./pubspec.lock.json)
        // {
          supportedFeatures = [ ];
        }
      )
      {
        command = [
          dart.fetchGitHashesScript
          "--input"
          ./pubspec.lock.json
          "--output"
          ./git-hashes.json
        ];
        supportedFeatures = [ ];
      }
    ];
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
