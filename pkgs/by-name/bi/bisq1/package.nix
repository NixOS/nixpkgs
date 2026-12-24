{
  stdenv,
  lib,
  makeBinaryWrapper,
  fetchurl,
  writeShellScript,
  makeDesktopItem,
  copyDesktopItems,
  imagemagick,
  zulu21,
  dpkg,
  zip,
  unzip,
  xz,
  gnupg,
  coreutils,
  tor,
  pkgsStatic,
  torsocks,

  # Native libraries required by the JavaFX natives that Bisq extracts from its bundled
  # javafx-graphics jar into ~/.openjfx/cache at runtime. Those .so files are
  # bare (no rpath), so every direct needed library must be on LD_LIBRARY_PATH.
  # The set below is exactly the verified closure (readelf NEEDED + ldd not_found=0).
  gtk3,
  glib,
  cairo,
  pango,
  atk,
  gdk-pixbuf,
  harfbuzz,
  freetype,
  fontconfig,
  libGL,
  libglvnd,
  libx11,
  libxtst,
  libxxf86vm,
}:

let
  # This is separated into its own file so it's easier for `update.sh`.
  sources = import ./sources.nix;

  version = sources.version;

  # JDK 21 is the toolchain required by docs/build.md. enableJavaFX is not
  # strictly required (Bisq bundles its own JavaFX jars), but mirrors the
  # sibling bisq2 package and gives a JDK that can host JavaFX.
  jdk = zulu21.override {
    enableJavaFX = true;
  };

  # JVM arguments sourced from bisq/desktop/build.gradle, applicationDefaultJvmArgs
  bisqJvmArgs = lib.concatStringsSep " " [
    "-XX:MaxRAM=8g"
    "-Xss1280k"
    "-XX:+UseG1GC"
    "-XX:MaxHeapFreeRatio=10"
    "-XX:MinHeapFreeRatio=5"
    "-XX:+UseStringDeduplication"
    "-Djava.net.preferIPv4Stack=true"
    "--add-opens=javafx.controls/javafx.scene.control.skin=ALL-UNNAMED"
  ];

  # JVM arguments added for nixpkgs, not present in the bisq source tree.
  nixpkgsJvmArgs = lib.concatStringsSep " " [
    # solving this error at application startup:
    # > class com.jfoenix.skins.JFXSpinnerSkin (in unnamed module @0x77ec78b9) cannot access class com.sun.javafx.scene.NodeHelper (in module javafx.graphics) because module javafx.graphics does not export com.sun.javafx.scene to unnamed module @0x77ec78b9
    "--add-exports=javafx.graphics/com.sun.javafx.scene=ALL-UNNAMED"

    # solving this error at application startup:
    # > class com.jfoenix.skins.JFXTabPaneSkin$TabHeaderContainer (in unnamed module @0x77ec78b9) cannot access class com.sun.javafx.scene.control.LambdaMultiplePropertyChangeListenerHandler (in module javafx.controls) because module javafx.controls does not export com.sun.javafx.scene.control to unnamed module @0x77ec78b9
    "--add-exports=javafx.controls/com.sun.javafx.scene.control=ALL-UNNAMED"

    # solving this error at application startup:
    # > class com.jfoenix.skins.JFXTabPaneSkin (in unnamed module @0x77ec78b9) cannot access class com.sun.javafx.scene.control.behavior.TabPaneBehavior (in module javafx.controls) because module javafx.controls does not export com.sun.javafx.scene.control.behavior to unnamed module @0x77ec78b9
    "--add-exports=javafx.controls/com.sun.javafx.scene.control.behavior=ALL-UNNAMED"
  ];

  bisq-launcher =
    args:
    writeShellScript "bisq-launcher" ''
      rm -f "$HOME/.local/share/Bisq/btc_mainnet/tor/version"
      exec "${lib.getExe jdk}" \
        ${bisqJvmArgs} \
        ${nixpkgsJvmArgs} \
        -classpath @out@/lib/app/desktop.jar:@out@/lib/app/* \
        ${args} bisq.desktop.app.BisqAppMain "$@"
    '';

  # keys taken from bisq/docs/release-process.md
  publicKey = {
    "E222AA02" = fetchurl {
      url = "https://github.com/bisq-network/bisq/releases/download/v${version}/E222AA02.asc";
      hash = sources."key-E222AA02-hash";
    };

    "4A133008" = fetchurl {
      url = "https://github.com/bisq-network/bisq/releases/download/v${version}/4A133008.asc";
      hash = sources."key-4A133008-hash";
    };

    "387C8307" = fetchurl {
      url = "https://github.com/bisq-network/bisq/releases/download/v${version}/387C8307.asc";
      hash = sources."key-387C8307-hash";
    };
  };

  binPath = lib.makeBinPath [
    coreutils
    tor
  ];

  libraryPath = lib.makeLibraryPath [
    gtk3
    glib
    cairo
    pango
    atk
    gdk-pixbuf
    harfbuzz
    freetype
    fontconfig
    libGL
    libglvnd
    libx11
    libxtst
    libxxf86vm
    stdenv.cc.cc
  ];

  staticTor =
    (pkgsStatic.tor.override {
      # There is no version of systemd libraries for *-unknown-linux-musl (what pkgsStatic uses).
      systemdLibs = null;
      # Bisq doen't use torsocks but the Tor package needs it to complete the build.
      inherit torsocks;
    }).overrideAttrs
      (old: {
        # Set all these options to force a truly static Tor binary
        env = removeAttrs (old.env or { }) [ "NIX_CFLAGS_LINK" ];
        LDFLAGS = (old.LDFLAGS or "") + " -static";

        # Don't run the Tor test suite.
        doCheck = false;
      });
in
stdenv.mkDerivation (finalAttrs: {
  inherit version;

  pname = "bisq1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/bisq-network/bisq/releases/download/v${version}/Bisq-64bit-${version}.deb";
    hash = sources."deb-hash";

    # Verify the upstream Debian package's detached PGP signature prior to use.
    # This ensures that a successful build of this Nix package requires the
    # signed Debian package to pass verification, preserving Bisq's trust model.
    nativeBuildInputs = [ gnupg ];
    downloadToTemp = true;

    postFetch = ''
      pushd $(mktemp -d)
      export GNUPGHOME=./gnupg
      mkdir -m 700 -p $GNUPGHOME
      ln -s $downloadedFile ./Bisq-64bit-${version}.deb
      ln -s ${finalAttrs.signature} ./signature.asc
      gpg --import ${publicKey."E222AA02"}
      gpg --import ${publicKey."4A133008"}
      gpg --import ${publicKey."387C8307"}
      gpg --batch --verify signature.asc Bisq-64bit-${version}.deb
      popd
      mv $downloadedFile $out
    '';
  };

  signature = fetchurl {
    url = "https://github.com/bisq-network/bisq/releases/download/v${version}/Bisq-64bit-${version}.deb.asc";
    hash = sources."sig-hash";
  };

  nativeBuildInputs = [
    copyDesktopItems
    dpkg
    imagemagick
    makeBinaryWrapper
    zip
    unzip
    xz
    gnupg
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "bisq";
      exec = "bisq";
      icon = "bisq";
      desktopName = "Bisq";
      genericName = "Decentralized bitcoin exchange";
      categories = [
        "Network"
        "P2P"
      ];
    })

    (makeDesktopItem {
      name = "bisq-hidpi";
      exec = "bisq-hidpi";
      icon = "bisq";
      desktopName = "Bisq (HiDPI)";
      genericName = "Decentralized bitcoin exchange";
      categories = [
        "Network"
        "P2P"
      ];
    })
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg -x $src .
    runHook postUnpack
  '';

  buildPhase = ''
    # Replace the embedded Tor binary with the Tor binary from Nixpkgs.
    runHook preBuild

    # Match tor-[version].jar paths.
    torJar=$(echo $PWD/opt/bisq/lib/app/tor-[0-9]*.jar)
    unzip -p "$torJar" tor.zip > tor.zip

    # Tor runs inside a sandbox so we have to copy it into the allowed paths,
    # not makeWrapper which links to the nix store.
    cp ${lib.getExe' staticTor "tor"} ./tor
    # To make the build deterministic, use -X and set times to date epoch with zip.
    touch -d "@$SOURCE_DATE_EPOCH" tor
    zip -d tor.zip 'lib*.so*'
    zip -X tor.zip tor
    touch -d "@$SOURCE_DATE_EPOCH" tor.zip
    zip -X "$torJar" tor.zip

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/bin
    cp -r opt/bisq/lib/app $out/lib

    install -D -m 777 ${bisq-launcher ""} $out/bin/bisq
    substituteAllInPlace $out/bin/bisq
    wrapProgram $out/bin/bisq --prefix PATH : ${binPath} --prefix LD_LIBRARY_PATH : ${libraryPath}

    install -D -m 777 ${bisq-launcher "-Dglass.gtk.uiScale=2.0"} $out/bin/bisq-hidpi
    substituteAllInPlace $out/bin/bisq-hidpi
    wrapProgram $out/bin/bisq-hidpi --prefix PATH : ${binPath} --prefix LD_LIBRARY_PATH : ${libraryPath}

    for n in 16 24 32 48 64 96 128 256; do
      size=$n"x"$n
      magick opt/bisq/lib/Bisq.png -resize $size bisq.png
      install -Dm644 -t $out/share/icons/hicolor/$size/apps bisq.png
    done

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Decentralized bitcoin exchange network (Bisq 1)";
    homepage = "https://bisq.network";
    mainProgram = "bisq";
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode
    ];
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      pmw
      alorans
    ];
    platforms = [
      "x86_64-linux"
    ];
  };
})
