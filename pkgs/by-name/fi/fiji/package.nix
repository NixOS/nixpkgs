{
  stdenv,
  lib,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  jdk21,
  makeDesktopItem,
  copyDesktopItems,
  glib,
  libGL,
  libx11,
  libxtst,
  libxxf86vm,
  pipewire,
  runCommand,
  unzip,
  wrapGAppsHook3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fiji";
  version = "20261215-1817";

  src = fetchurl {
    url = "https://downloads.imagej.net/fiji/archive/latest/${finalAttrs.version}/fiji-latest-portable-nojava.zip";
    hash = "sha256-juFxnkK0ntmGEYfuTFhtk97LMgZA6+2KygtJCwgXz5M=";
  };

  dontBuild = true;
  strictDeps = true;

  # Only unpack the native JARs and libraries for this platform.
  unpackCmd = ''
    unzip -q "$curSrc" -x 'Fiji/jars/*/*' 'Fiji/lib/*/*' &&
    unzip -q "$curSrc" 'Fiji/jars/linux64/*' 'Fiji/lib/linux64/*'
  '';

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
    makeWrapper
    copyDesktopItems
    unzip
  ];

  buildInputs = [ (lib.getLib stdenv.cc.cc) ];

  # Jaunch loads libX11.so dynamically.
  runtimeDependencies = [ libx11 ];

  desktopItems = [
    (makeDesktopItem {
      name = "fiji";
      exec = "fiji %F";
      tryExec = "fiji";
      icon = "fiji";
      mimeTypes = [ "image/*" ];
      comment = "Scientific Image Analysis";
      desktopName = "Fiji Is Just ImageJ";
      genericName = "Fiji Is Just ImageJ";
      categories = [
        "Education"
        "Science"
        "ImageProcessing"
      ];
      startupNotify = true;
      startupWMClass = "sc-fiji-Fiji";
    })
  ];

  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,fiji,share/icons/hicolor/256x256/apps}

    cp -R config images jars lib licenses luts macros plugins scripts WELCOME.md $out/fiji/
    install -m755 fiji-linux-x64 $out/fiji/
    find $out/fiji/config/jaunch -maxdepth 1 -name 'jaunch-*' ! -name 'jaunch-linux-x64' -delete

    # Nix handles desktop integration, Java and updates. Fail if Jaunch's
    # configuration changes so these overrides don't silently stop working.
    config=$out/fiji/config/jaunch/fiji.toml
    for pattern in '-Dscijava\.app\.executable=' '-Dscijava\.app\.java-version-recommended=' '--update|' '|apply-update'; do
      if ! grep -q -- "$pattern" "$config"; then
        echo "Missing $pattern in $config" >&2
        exit 1
      fi
      sed -i "/$pattern/d" "$config"
    done

    # ImageJ's public API references updater classes. Removing the JARs
    # breaks reflection in scripting languages such as Groovy.
    cat <<'EOF' > $out/fiji/config/jaunch/extra-nix.toml
    jaunch-version = 2
    jvm.runtime-args = [
      'JAVA:9+|--add-modules=javafx.swing',
      '-Dscijava.plugin.blocklist=net.imagej.updater.*:net.imagej.ui.swing.updater.*:net.imagej.plugins.uploaders.*',
    ]
    EOF

    ln $out/fiji/images/icon.png $out/share/icons/hicolor/256x256/apps/fiji.png

    runHook postInstall
  '';

  postFixup = ''
    # JavaFX and JOGL extract native libraries from JARs at runtime.
    makeWrapper $out/fiji/fiji-linux-x64 $out/bin/fiji \
      --prefix PATH : ${lib.makeBinPath [ jdk21 ]} \
      --set JAVA_HOME ${jdk21.home} \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          glib
          libGL
          libxtst
          libxxf86vm
          # AWT loads PipeWire dynamically for screen capture on Wayland.
          pipewire
        ]
      } \
      "''${gappsWrapperArgs[@]}"
  '';

  passthru.tests.scripting =
    runCommand "fiji-scripting-test"
      {
        nativeBuildInputs = [ finalAttrs.finalPackage ];
      }
      ''
        export HOME="$TMPDIR"
        export JAVA_TOOL_OPTIONS="-Duser.home=$HOME"

        cat > test.ijm <<'EOF'
        newImage("test", "8-bit white", 12, 15, 1);
        run("Invert");
        print("pixel", getPixel(1, 1));
        EOF
        cat > test.groovy <<'EOF'
        #@ net.imagej.ImageJ ij
        assert !ij.plugin().getPlugins().any { it.className.startsWith("net.imagej.updater.") }
        println("ImageJ " + ij.getVersion())
        EOF

        # Script errors can leave Fiji's exit status at zero.
        fiji --headless --heap 1g -macro "$PWD/test.ijm" | tee macro.log
        grep -Fxq 'pixel 0' macro.log
        fiji --headless --heap 1g --run "$PWD/test.groovy" | tee groovy.log
        grep -Eq '^ImageJ [0-9]+' groovy.log
        touch "$out"
      '';

  meta = {
    homepage = "https://imagej.net/software/fiji/";
    description = "Batteries-included distribution of ImageJ2, bundling a lot of plugins which facilitate scientific image analysis";
    mainProgram = "fiji";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode
    ];
    license = with lib.licenses; [
      gpl2Plus
      gpl3Plus
      bsd2
      publicDomain
    ];
    maintainers = [ ];
  };
})
