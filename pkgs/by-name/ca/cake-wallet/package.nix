{
  lib,
  callPackage,
  desktop-file-utils,
  fetchFromGitHub,
  flutter341,
  fprintd,
  llvmPackages,
  runCommand,
  sqlcipher,
}:

let
  version = "6.7.0";
  flutter = flutter341;
  engine = "${flutter.cacheDir.flutterPlatform.universal}/bin/cache/artifacts/engine";

  upstreamSrc = fetchFromGitHub {
    owner = "cake-tech";
    repo = "cake_wallet";
    tag = "v${version}";
    hash = "sha256-w1xBzi5rfR9DkCfIfVngFdyj5Zgei/cZ4sRmPgGL3sY=";
  };

  torchDart = fetchFromGitHub {
    owner = "MrCyjaneK";
    repo = "torch_dart";
    rev = "0aa029e4dce8162d0650918f1ac5ada6df87f991";
    hash = "sha256-Ynr/sS1SwX0Fl2GF8oJ6DWL/z8q6Yisk5ngApMVzm+g=";
  };

  reownFlutter = fetchFromGitHub {
    owner = "cake-tech";
    repo = "reown_flutter";
    rev = "8a6d79ef7a268c493eeba45feef9991eea119bbd";
    hash = "sha256-n3mUCSGACFMhV2y7Qffr/hRFgadRWJNgGJOuJCt3+hE=";
  };

  mweb = callPackage ./mweb.nix { inherit upstreamSrc version; };

  # Pub needs the generated manifest and both path dependencies before configuration.
  src = runCommand "cake-wallet-${version}-source" { nativeBuildInputs = [ flutter.dart ]; } ''
    cp -R ${upstreamSrc} "$out"
    chmod -R u+w "$out"
    cd "$out"
    cp -R ${torchDart} scripts/torch_dart
    cp -R ${reownFlutter} scripts/reown_flutter

    source scripts/linux/app_env.sh cakewallet
    dart tool/generate_pubspec.dart
    dart tool/configure.dart \
      --monero --bitcoin --ethereum --polygon --nano --bitcoinCash --solana \
      --tron --wownero --zcash --dogecoin --base --arbitrum --bsc --robinhood --excludeFlutterSecureStorage
    substituteInPlace pubspec.yaml \
      --replace-fail "version: 0.0.0" "version: $APP_LINUX_VERSION+$APP_LINUX_BUILD_NUMBER"
  '';

  # Use the same source for the Dart bindings and the Rust library.
  cargoPlugin =
    name: file:
    { src, version, ... }:
    let
      library = callPackage file { inherit src; };
    in
    runCommand "${name}-${version}" { inherit (src) passthru; } ''
      cp -R ${src} "$out"
      cd "$out/${src.packageRoot}/linux"
      chmod u+w CMakeLists.txt
      echo 'set(${name}_bundled_libraries "${library}/lib/lib${name}.so" PARENT_SCOPE)' > CMakeLists.txt
    '';
in
flutter.buildFlutterApplication (finalAttrs: {
  pname = "cake-wallet";
  inherit version src;

  pubspecLock = lib.importJSON ./pubspec.lock.json;
  gitHashes = lib.importJSON ./git-hashes.json;

  customSourceBuilders = {
    dnssec_proof = cargoPlugin "dnssec_proof" ./dnssec-proof.nix;
    rlz = cargoPlugin "rlz" ./rlz.nix;
    sp_scanner = cargoPlugin "sp_scanner" ./sp-scanner.nix;
    payjoin = callPackage ./payjoin.nix { };
  };

  # Rive's bundled HarfBuzz and SheenBidi trigger warnings with newer Clang.
  env.NIX_CFLAGS_COMPILE = "-Wno-error";

  runtimeDependencies = [
    "${placeholder "out"}/app/${finalAttrs.pname}"
    mweb
    # rlz needs SQLite symbols that Dart's bundled SQLCipher does not export
    sqlcipher
    finalAttrs.finalPackage.moneroC
    finalAttrs.finalPackage.wowneroC
  ];

  extraWrapProgramArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ fprintd ])
  ];

  postPatch = ''
    # Nix supplies the native wallet libraries
    sed -i '/^if(CMAKE_SYSTEM_PROCESSOR /,/^install(TARGETS /{ /^install(TARGETS /!d; }' linux/CMakeLists.txt
  '';

  preBuild = ''
    # Keep the public build constants stable across upgrades.
    dart --packages=.dart_tool/package_config.json \
      tool/generate_new_secrets.dart \
      salt=00000000000000000000000000000000 \
      keychainSalt=000000000000000000000000 \
      key=00000000000000000000000000000000 \
      walletSalt=00000000 \
      shortKey=000000000000000000000000 \
      backupSalt=0000000000000000 \
      backupKeychainSalt=000000000000000000000000 \
      walletGroupSalt=00000000000000000000000000000000

    # Point the generators at the writable copies of the local packages.
    jq --arg source "file://${src}/" --arg root "file://$PWD/" '
      .packages[].rootUri |= (
        if startswith($source) then $root + (ltrimstr($source) | ltrimstr("/"))
        elif startswith("../") then $root + ltrimstr("../")
        else . end
      )
    ' .dart_tool/package_config.json > package_config.json
    mv package_config.json .dart_tool/package_config.json

    jq 'del(.packages[] | select(.name == "cake_wallet"))' \
      .dart_tool/package_config.json > local_package_config.json

    substituteInPlace cw_mweb/ffigen_config.yaml \
      --replace-fail 'android/src/main/jniLibs/arm64-v8a/libmweb.h' '${mweb}/include/libmweb.h'
    printf '\nllvm-path:\n  - ${lib.getLib llvmPackages.libclang}\n' >> cw_mweb/ffigen_config.yaml

    # These subpackages list a development dependency missing from the root lockfile
    sed -i '/^  flutter_lints:/d' cw_{evm,solana,tron}/pubspec.yaml

    for package in cw_*/; do
      install -Dm644 local_package_config.json "$package/.dart_tool/package_config.json"
    done
    (cd cw_mweb && packageRun ffigen --config ffigen_config.yaml)

    # Use upstream's build order with the dependencies prepared by the Dart hook
    substituteInPlace model_generator.sh \
      --replace-fail 'flutter pub get --offline || flutter pub get' ':' \
      --replace-fail 'dart run build_runner' 'packageRun build_runner'
    (source ./model_generator.sh -j "$NIX_BUILD_CORES")
    dart --packages=.dart_tool/package_config.json tool/generate_localization.dart

    # Compile in place because --out-dir flattens the directory tree
    packageRun vector_graphics_compiler \
      --input-dir res/pictures \
      --concurrency "$NIX_BUILD_CORES" \
      --libpathops ${engine}/linux-*/libpath_ops.so \
      --libtessellator ${engine}/linux-*/libtessellator.so
    (cd res/pictures && find . -name '*.svg.vec' -exec cp --parents -t ../../assets/new-ui {} +)
  '';

  postInstall = ''
    install -Dm644 -t "$out/share/applications" linux/com.cakewallet.CakeWallet.desktop
    for size in 120 180 1024; do
      install -Dm644 "assets/images/cakewallet_icon_$size.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/com.cakewallet.CakeWallet.png"
    done
  '';

  nativeInstallCheckInputs = [ desktop-file-utils ];
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    desktop-file-validate "$out/share/applications/com.cakewallet.CakeWallet.desktop"

    # Load the native libraries together, as they share a process at runtime
    cat > check.dart <<'DART'
    import 'dart:ffi';

    void main(List<String> names) {
      for (final name in names) {
        DynamicLibrary.open('lib$name.so');
      }
    }
    DART
    LD_LIBRARY_PATH="$APPLICATION_LD_LIBRARY_PATH" LD_BIND_NOW=1 \
      dart --disable-dart-dev check.dart \
      dnssec_proof payjoin_ffi_wrapper rlz sp_scanner mweb monero_wallet2_api_c wownero_wallet2_api_c
    runHook postInstallCheck
  '';

  passthru =
    let
      walletLibrary =
        coin:
        callPackage ./monero-c.nix {
          inherit coin;
          src = finalAttrs.finalPackage.pubspecLock.dependencySources.monero;
        };
    in
    {
      inherit
        upstreamSrc
        torchDart
        reownFlutter
        mweb
        ;
      moneroC = walletLibrary "monero";
      wowneroC = walletLibrary "wownero";
      updateScript = ./update.sh;
    };

  meta = {
    description = "Non-custodial multi-currency crypto wallet";
    homepage = "https://cakewallet.com/";
    changelog = "https://github.com/cake-tech/cake_wallet/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iamanaws ];
    mainProgram = "cake_wallet";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
