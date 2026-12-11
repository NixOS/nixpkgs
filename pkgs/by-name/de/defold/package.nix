{
  addDriverRunpath,
  buildFHSEnv,
  cairo,
  copyDesktopItems,
  fetchurl,
  fontconfig,
  freetype,
  gdk-pixbuf,
  git,
  glib,
  gnused,
  gobject-introspection,
  gtk3,
  lib,
  libGL,
  libGLU,
  libgbm,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  libxrender,
  libxtst,
  libxxf86vm,
  makeDesktopItem,
  makeWrapper,
  openal,
  openjdk25,
  pango,
  stdenv,
  versionCheckHook,
  vulkan-loader,
  writeScript,
  zlib,
  uiScale ? "1.0",
}:
let
  pname = "defold";
  version = "1.14.2";

  defold = stdenv.mkDerivation {
    inherit pname version;

    src = fetchurl {
      url = "https://github.com/defold/defold/releases/download/${version}/Defold-x86_64-linux.tar.gz";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-WvId8rKxBg9J/Aqz00XYtuevRbpgSJxril/pXCObTxs=";
=======
<<<<<<< HEAD
      hash = "sha256-WvId8rKxBg9J/Aqz00XYtuevRbpgSJxril/pXCObTxs=";
=======
      hash = "sha256-PonhK3iN5A7WDMagAhGZYdAaBNoQ7EBXIPsNAMduFvM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-PonhK3iN5A7WDMagAhGZYdAaBNoQ7EBXIPsNAMduFvM=";
=======
      hash = "sha256-WvId8rKxBg9J/Aqz00XYtuevRbpgSJxril/pXCObTxs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    dontBuild = true;
    dontConfigure = true;
    dontStrip = true;

    nativeBuildInputs = [
      addDriverRunpath
      copyDesktopItems
      gnused
      openjdk25
      makeWrapper
    ];

    installPhase = ''
      runHook preInstall
      # Install Defold assets, but not the bundled JDK
      install -m 755 -D Defold $out/share/defold/Defold
      install -m 644 -D config $out/share/defold/config
      install -m 444 -D logo_blue.png $out/share/defold/logo_blue.png
      install -m 444 -D logo_blue.png \
          $out/share/icons/hicolor/512x512/apps/defold.png
      mkdir -p $out/share/defold/packages
      cp -a packages/defold-*.jar $out/share/defold/packages/
      runHook postInstall
    '';

    postFixup = ''
      # Devendor bundled JDK; it segfaults on NixOS
      JDK_VER=$(sed -n 's/.*\/\(jdk-[^/]*\).*/\1/p' $out/share/defold/config)
      ln -s ${openjdk25} $out/share/defold/packages/${openjdk25.name}
      sed -i "s|packages/$JDK_VER|packages/${openjdk25.name}|" $out/share/defold/config

      # Disable editor updates; Nix will handle updates
      sed -i 's/\(channel = \).*/\1/' $out/share/defold/config

      # Scale the UI
      sed -i "s|^linux =|linux = -Dglass.gtk.uiScale=${uiScale}|" $out/share/defold/config
      addDriverRunpath $out/share/defold/Defold

      makeWrapper "$out/share/defold/Defold" "$out/bin/Defold" --prefix LD_LIBRARY_PATH : ${openjdk25}/lib/openjdk/lib
      makeWrapper ${lib.getExe' openjdk25 "java"} "$out/bin/defold-bob" --add-flags "--enable-native-access=ALL-UNNAMED -cp $(echo $out/share/defold/packages/defold-*.jar) com.dynamo.bob.Bob"
    '';

    doInstallCheck = true;
    nativeInstallCheckInputs = [ versionCheckHook ];
    versionCheckProgram = "${placeholder "out"}/bin/defold-bob";

    desktopItems = [
      (makeDesktopItem {
        name = "defold-editor";
        desktopName = "Defold";
        comment = "An out of the box, turn-key solution for multi-platform game development";
        keywords = [
          "Game"
          "Development"
        ];
        exec = "defold";
        terminal = false;
        type = "Application";
        icon = "defold";
        categories = [
          "Development"
          "IDE"
        ];
        startupNotify = true;
        startupWMClass = "com.defold.editor.Start";
      })
    ];
  };
in
buildFHSEnv {
  name = pname;

  targetPkgs = pkgs: [
    cairo
    defold
    fontconfig
    freetype
    gdk-pixbuf
    git
    glib
    gobject-introspection
    gtk3
    libGL
    libGLU
    libgbm
    libx11
    libxcursor
    libxext
    libxi
    libxrandr
    libxrender
    libxtst
    libxxf86vm
    openal
    pango
    vulkan-loader
    zlib
  ];

  runScript = "Defold";

  extraInstallCommands = ''
    mkdir -p $out/share/applications $out/share/icons/hicolor/512x512/apps
    ln -s ${defold}/bin/defold-bob $out/bin/defold-bob
    ln -s ${defold}/share/applications/*.desktop $out/share/applications/
    ln -s ${defold}/share/icons/hicolor/512x512/apps/defold.png $out/share/icons/hicolor/512x512/apps/defold.png
  '';

  passthru = {
    updateScript = writeScript "update-defold" ''
      #!/usr/bin/env nix-shell
      #!nix-shell -i bash -p curl jq nix-update
      version=$(curl -s https://d.defold.com/editor-alpha/info.json | jq -r .version)
      nix-update defold --version "$version"
    '';
  };

  meta = {
    description = "Game engine for high-performance cross-platform games";
    longDescription = ''
      Defold is a completely free to use game engine for development
      of desktop, mobile, console and web games.
    '';
    homepage = "https://www.defold.com";
    license = {
      fullName = "Defold License";
      /**
        The Defold License is derived from Apache-2.0 but prohibits commercializing
        the engine itself (or derivatives) as a "Game Engine Product"
        (authoring + runtime software).
      */
      free = false;
      redistributable = true;
      url = "https://defold.com/license/";
    };
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [ atomicptr ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "defold";
  };
}
