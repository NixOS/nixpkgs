import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

// The Rust library is prebuilt by the Nix source builder and shipped in lib/.
void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;
    final root = input.packageRoot.toFilePath();
    final separator = root.endsWith('/') ? '' : '/';
    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: 'super_native_extensions_native',
        linkMode: DynamicLoadingBundled(),
        file: Uri.file('$root${separator}lib/libsuper_native_extensions_native.so'),
      ),
    );
  });
}
