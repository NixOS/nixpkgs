{
  lib,
  stdenv,
  cmake,
  coreutils,
  fcitx5,
  fetchFromGitHub,
  gawk,
  glib,
  gnugrep,
  gnused,
  gobject-introspection,
  gtk3,
  ibus,
  kdePackages,
  ninja,
  pkg-config,
  python3,
  wrapGAppsHook3,
}:

let
  pythonEnv = python3.withPackages (ps: [ ps.pygobject3 ]);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "vielotus";
  version = "2.1.8";

  src = fetchFromGitHub {
    owner = "stevedat";
    repo = "VieLotus-IM";
    tag = "v${finalAttrs.version}";
    hash = "sha256-s6foQtiUNWGJVuF1OeCjG3IkM8UWCY3yiEHG5qY804w=";
  };

  postPatch = ''
    substituteInPlace CrossPlatform/ibus-vielotus/vielotus.xml.in \
      --replace-fail "/usr/bin/vielotus-settings" "${placeholder "out"}/bin/vielotus-settings"
    substituteInPlace CrossPlatform/ibus-vielotus/src/main.c \
      --replace-fail "/usr/bin/vielotus-settings" "${placeholder "out"}/bin/vielotus-settings" \
      --replace-fail "/usr/share/ibus-vielotus/typing-modes.yml" "${placeholder "out"}/share/ibus-vielotus/typing-modes.yml"
    substituteInPlace CrossPlatform/fcitx5-vielotus/src/vielotus_engine.cpp \
      --replace-fail "/usr/bin/vielotus-settings" "${placeholder "out"}/bin/vielotus-settings" \
      --replace-fail "/usr/share/fcitx5/vielotus/typing-modes.yml" "${placeholder "out"}/share/fcitx5/vielotus/typing-modes.yml"
    substituteInPlace CrossPlatform/packaging/linux/vielotus.desktop \
      --replace-fail "Exec=/usr/bin/vielotus-settings" "Exec=${placeholder "out"}/bin/vielotus-settings"
    substituteInPlace CrossPlatform/packaging/linux/vielotus-settings \
      --replace-fail "/usr/bin/vielotus-settings" "${placeholder "out"}/bin/vielotus-settings" \
      --replace-fail '"/usr/lib/libVieLotusCAPI.so*",' '"${placeholder "out"}/lib/libVieLotusCAPI.so*", "/usr/lib/libVieLotusCAPI.so*",' \
      --replace-fail '"/usr/lib/fcitx5/vielotus.so",' '"${placeholder "out"}/lib/fcitx5/vielotus.so", "/usr/lib/fcitx5/vielotus.so",' \
      --replace-fail '"/usr/lib/ibus/ibus-engine-vielotus",' '"${placeholder "out"}/libexec/ibus-engine-vielotus", "/usr/lib/ibus/ibus-engine-vielotus",'
  '';

  nativeBuildInputs = [
    cmake
    gobject-introspection
    kdePackages.extra-cmake-modules
    ninja
    pkg-config
    python3
    wrapGAppsHook3
  ];

  buildInputs = [
    fcitx5
    glib
    gtk3
    ibus
    kdePackages.extra-cmake-modules
    pythonEnv
  ];

  __structuredAttrs = true;
  strictDeps = true;
  dontUseCmakeConfigure = true;
  dontWrapGApps = true;

  buildPhase = ''
    runHook preBuild

    cmake -G Ninja -S CrossPlatform/capi-native -B build-core \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=$out \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DCMAKE_INSTALL_RPATH=$out/lib \
      -DVIELOTUS_INSTALL_DEV=ON \
      -DVIELOTUS_ENABLE_GLOBAL_LATIN=ON
    cmake --build build-core -j$NIX_BUILD_CORES

    cmake -G Ninja -S CrossPlatform/fcitx5-vielotus -B build-fcitx5 \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=$out \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DCMAKE_INSTALL_RPATH=$out/lib \
      -DFCITX_INSTALL_LIBDIR=$out/lib \
      -DFCITX_INSTALL_PKGDATADIR=$out/share/fcitx5 \
      -DVIELOTUS_LIB_PATH=$PWD/build-core/libVieLotusCAPI.so \
      -DVIELOTUS_INCLUDE_DIR=$PWD/Sources/VieLotusCAPI/include
    cmake --build build-fcitx5 -j$NIX_BUILD_CORES

    cmake -G Ninja -S CrossPlatform/ibus-vielotus -B build-ibus \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=$out \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DCMAKE_INSTALL_LIBEXECDIR=libexec \
      -DCMAKE_INSTALL_RPATH=$out/lib \
      -DLIBEXECDIR=$out/libexec \
      -DVIELOTUS_LIB_PATH=$PWD/build-core/libVieLotusCAPI.so
    cmake --build build-ibus -j$NIX_BUILD_CORES

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cmake --install build-core
    ln -sf libVieLotusCAPI.so.0 $out/lib/libVieLotusCAPI.so

    cmake --install build-fcitx5
    cmake --install build-ibus

    install -Dm644 Resources/typing-modes.yml $out/share/vielotus/typing-modes.yml
    install -Dm644 CrossPlatform/packaging/linux/70-vielotus-uinput.rules \
      $out/lib/udev/rules.d/70-vielotus-uinput.rules
    install -Dm755 CrossPlatform/packaging/linux/vielotus-settings $out/bin/vielotus-settings
    ln -sf vielotus-settings $out/bin/vielotus
    install -Dm644 CrossPlatform/packaging/linux/vielotus-settings.1 \
      $out/share/man/man1/vielotus-settings.1
    ln -sf vielotus-settings.1 $out/share/man/man1/vielotus.1
    install -Dm644 CrossPlatform/packaging/linux/vielotus.desktop \
      $out/share/applications/vielotus.desktop
    install -Dm644 CrossPlatform/packaging/linux/org.vielotus.VieLotus.metainfo.xml \
      $out/share/metainfo/org.vielotus.VieLotus.metainfo.xml

    for sz in 16x16 24x24 32x32 48x48 64x64 128x128 256x256 512x512; do
      if [ -f "CrossPlatform/linux-icons/hicolor_''${sz}_apps/vielotus.png" ]; then
        install -Dm644 "CrossPlatform/linux-icons/hicolor_''${sz}_apps/vielotus.png" \
          "$out/share/icons/hicolor/''${sz}/apps/vielotus.png"
      fi
    done

    runHook postInstall
  '';

  postFixup = ''
    wrapGApp $out/bin/vielotus-settings \
      --set VIELOTUS_PYTHON "${lib.getExe pythonEnv}" \
      --prefix PATH : "${
        lib.makeBinPath [
          pythonEnv
          coreutils
          gawk
          gnugrep
          gnused
        ]
      }"
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    LD_LIBRARY_PATH=$PWD/build-core ./build-ibus/ibus-engine-vielotus --self-test
    runHook postCheck
  '';

  meta = {
    description = "Vietnamese and multilingual input method engine shared across IBus and Fcitx5";
    homepage = "https://senboard.app";
    downloadPage = "https://github.com/stevedat/VieLotus-IM/releases";
    changelog = "https://github.com/stevedat/VieLotus-IM/releases/tag/v${finalAttrs.version}";
    # Dual-licensed GPL-3.0-only OR LicenseRef-VieLotus-Commercial; packaged under GPL-3.0-only
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ stevedat ];
    platforms = lib.platforms.linux;
    mainProgram = "vielotus-settings";
  };
})
