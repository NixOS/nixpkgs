{ runCommand, rustPlatform }:

{ src, version, ... }:

let
  payjoin = rustPlatform.buildRustPackage {
    pname = "cake-wallet-payjoin";
    inherit src version;
    sourceRoot = "${src.name}/native";
    cargoHash = "sha256-f87MR5sJYo0mZTH02lD/gokwsuVJ+zVWXIEq+yb6WAo=";

    postInstall = ''rm "$out/lib/libpayjoin_ffi_wrapper.a"'';
  };
in
runCommand "payjoin-${version}" { inherit (src) passthru; } ''
  cp -R ${src} "$out"
  chmod u+w "$out/hook/build.dart"
  # Register the prebuilt native asset without invoking Cargo from Dart.
  cat > "$out/hook/build.dart" <<'DART'
  import 'package:code_assets/code_assets.dart';
  import 'package:hooks/hooks.dart';

  void main(List<String> args) async {
    await build(args, (input, output) async {
      if (!input.config.buildCodeAssets) return;
      output.assets.code.add(CodeAsset(
        package: input.packageName,
        name: 'uniffi:payjoin_ffi',
        linkMode: DynamicLoadingBundled(),
        file: Uri.file('${payjoin}/lib/libpayjoin_ffi_wrapper.so'),
      ));
    });
  }
  DART
''
