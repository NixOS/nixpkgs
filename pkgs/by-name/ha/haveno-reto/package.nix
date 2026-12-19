{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  gradle_8,
  jdk21,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  monero-cli,
  protobuf_34,
  protoc-gen-grpc-java,
  tor,
  xz,
  zip,
}:

let
  gradle = gradle_8;
  jdk = jdk21.override { enableJavaFX = true; };

  monero = monero-cli.overrideAttrs (old: {
    pname = "monero-haveno";
    version = "0.18.5.4-haveno-release20";

    src = fetchFromGitHub {
      owner = "haveno-dex";
      repo = "monero";
      rev = "f12edee6359049c39803d7a0f8e1655ccd3f8c58";
      hash = "sha256-PIE4ecD74M0SzsIH68yOyTckWZVyR/1zt+iQ9sqMXLc=";
    };

    postPatch =
      let
        supercop = fetchFromGitHub {
          owner = "monero-project";
          repo = "supercop";
          rev = "633500ad8c8759995049ccd022107d1fa8a1bbc9";
          hash = "sha256-26UmESotSWnQ21VbAYEappLpkEMyl0jiuCaezRYd/sE=";
        };
        trezor-common = fetchFromGitHub {
          owner = "trezor";
          repo = "trezor-common";
          rev = "bff7fdfe436c727982cc553bdfb29a9021b423b0";
          hash = "sha256-VNypeEz9AV0ts8X3vINwYMOgO8VpNmyUPC4iY3OOuZI=";
        };
      in
      ''
        rmdir external/{supercop,trezor-common}
        ln -sf ${supercop} external/supercop
        ln -sf ${trezor-common} external/trezor-common
        cp -r . $source
      '';

    meta = old.meta // {
      homepage = "https://github.com/haveno-dex/monero";
    };
  });

  # match version with gRPC runtime in `gradle/libs.versions.toml`
  grpcJavaPlugin = protoc-gen-grpc-java.overrideAttrs (old: rec {
    version = "1.81.0";
    src = fetchurl {
      url = "https://repo1.maven.org/maven2/io/grpc/protoc-gen-grpc-java/${version}/protoc-gen-grpc-java-${version}-linux-x86_64.exe";
      hash = "sha256-T3WWxgoTdSS1TysR2Vb6IA8/6XZ43hzd2CfRCVQlD30=";
    };
  });

  apps = [
    "desktop"
    "daemon"
    "cli"
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "haveno-reto";
  version = "1.14.0";

  src = fetchFromGitHub {
    owner = "retoaccess1";
    repo = "haveno-reto";
    tag = "v${finalAttrs.version}-reto-release";
    hash = "sha256-T7rXiEVhAMnahgvjbKPEa6pLLlbUrYssjzo1+Q/sAAg=";
  };

  postPatch = ''
    substituteInPlace build.gradle \
      --replace-fail 'artifact = "com.google.protobuf:protoc:''${libs.versions.protobuf.get()}"' \
        'path = "${lib.getExe' protobuf_34 "protoc"}"' \
      --replace-fail 'artifact = "io.grpc:protoc-gen-grpc-java:''${libs.versions.grpc.get()}"' \
        'path = "${lib.getExe' grpcJavaPlugin "protoc-gen-grpc-java"}"' \
      --replace-fail "dependsOn tasks.named('havenoDeps') // before both test and build" ""

    # use `monerod` and `monero-wallet-rpc` from nix, and don't copy them to the data dir
    substituteInPlace core/src/main/java/haveno/core/api/XmrLocalNode.java \
      --replace-fail 'return XmrWalletService.getMoneroBinsDir() + File.separator + MONEROD_NAME;' \
        'return "${lib.getExe' monero "monerod"}";'
    substituteInPlace core/src/main/java/haveno/core/xmr/wallet/XmrWalletService.java \
      --replace-fail 'return getMoneroBinsDir() + File.separator + MONERO_WALLET_RPC_NAME;' \
        'return "${lib.getExe' monero "monero-wallet-rpc"}";' \
      --replace-fail '(update && !FileUtil.resourceEqualToFile' '(false && !FileUtil.resourceEqualToFile'
    substituteInPlace core/src/main/java/haveno/core/app/HavenoSetup.java \
      --replace-fail '(config.updateXmrBinaries && !FileUtil.resourceEqualToFile' \
        '(false && !FileUtil.resourceEqualToFile'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gradle
    jdk
    makeWrapper
    copyDesktopItems
    xz
    zip
  ];

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    pkg = finalAttrs.finalPackage;
    data = ./deps.json;
  };

  __darwinAllowLocalNetworking = true;

  gradleFlags = [
    "-Dorg.gradle.java.home=${jdk}"
    "-Porg.gradle.java.installations.auto-download=false"
  ];

  gradleBuildTask = lib.concatMapStringsSep " " (app: ":${app}:installDist") apps;
  gradleUpdateTask = finalAttrs.gradleBuildTask;

  # tests need network access
  doCheck = false;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/haveno/lib $out/bin
    ${lib.concatMapStrings (app: ''
      cp -n ${app}/build/app/lib/*.jar $out/share/haveno/lib/
    '') apps}

    rm $out/share/haveno/lib/javafx-*.jar

    # the bundled Tor expects interpreter `/lib64/ld-linux-x86-64.so.2`, which we don't have in nixpkgs
    torJars=($out/share/haveno/lib/tor-binary-linux64-*.jar)
    if [ ''${#torJars[@]} -ne 1 ] || [ ! -e "''${torJars[0]}" ]; then
      echo "expected exactly one tor-binary-linux64 jar, found: ''${torJars[*]}" >&2
      exit 1
    fi
    mkdir -p tor/native/linux/x64
    makeWrapper ${lib.getExe' tor "tor"} tor/tor
    tar -C tor -cf - ./tor | xz > tor/native/linux/x64/tor.tar.xz
    (cd tor && zip ''${torJars[0]} native/linux/x64/tor.tar.xz >/dev/null)

    for app in ${lib.concatStringsSep " " apps}; do
      script=$app/build/app/bin/haveno-$app
      # the main class comes after the classpath line
      mainClass=$(sed -n -E '/-classpath "\$CLASSPATH" \\$/{n;s/^ *([a-zA-Z0-9_.]+) \\$/\1/p}' $script)
      jvmOpts=$(sed -n -E "s/^DEFAULT_JVM_OPTS='(.*)'$/\1/p" $script | sed -e 's/"//g')
      classpath=$(sed -n -E 's/^CLASSPATH=(.*)$/\1/p' $script \
        | tr ':' '\n' | grep -v '/javafx-' | sed -e "s|\$APP_HOME/lib|$out/share/haveno/lib|" | paste -sd:)
      if [ -z "$mainClass" ] || [ -z "$classpath" ]; then
        echo "cannot read the start script $script" >&2
        exit 1
      fi
      makeWrapper ${lib.getExe' jdk "java"} $out/bin/haveno-$app \
        --add-flags "$jvmOpts -classpath $classpath $mainClass"
    done

    install -Dm644 desktop/package/linux/haveno.svg $out/share/icons/hicolor/scalable/apps/haveno-reto.svg

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "haveno-reto";
      exec = "haveno-desktop";
      icon = "haveno-reto";
      desktopName = "RetoSwap";
      genericName = "Decentralized Monero exchange";
      comment = finalAttrs.meta.description;
      categories = [
        "Network"
        "P2P"
      ];
    })
  ];

  passthru = {
    inherit monero;
  };

  meta = {
    description = "Decentralized peer-to-peer exchange for Monero, the RetoSwap network of Haveno";
    homepage = "https://retoswap.com";
    downloadPage = "https://github.com/retoaccess1/haveno-reto/releases";
    license = lib.licenses.agpl3Only;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # Maven dependencies
      binaryNativeCode # protoc-gen-grpc-java
    ];
    maintainers = [ ];
    mainProgram = "haveno-desktop";
    platforms = [ "x86_64-linux" ];
  };
})
