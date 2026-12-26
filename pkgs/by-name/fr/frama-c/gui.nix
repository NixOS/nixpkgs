{
  lib,
  stdenv,
  fetchYarnDeps,
  yarn,
  fixup-yarn-lock,
  yarnConfigHook,
  nodejs_24,
  electron,

  # Original Frama-C, used for its version and src attributes.
  frama-c,

  # Potentially wrapped Frama-C command used to generate
  # the Typescript API code, and launched by the GUI.
  frama-c-bin ? frama-c,

  makeWrapper,
  makeBinaryWrapper,
  makeDesktopItem,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "frama-c-gui";
  inherit (frama-c) version slang src;

  __structuredAttrs = true;

  sourceRoot = "${finalAttrs.src.name}/ivette";

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/ivette/yarn.lock";
    hash = "sha256-U3WgbQvQcLyt8qK8JfMKHa+/1kwMampF4o/xOV3hrss=";
  };

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  strictDeps = true;

  nativeBuildInputs = [
    yarnConfigHook
    nodejs_24
    yarn
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    makeBinaryWrapper
  ];

  patches = [
    ./0001-hard-code-framacBin.patch
  ];

  postPatch = ''
    substituteInPlace src/frama-c/server.ts \
      --subst-var-by framacBin "${lib.getExe frama-c-bin}"
  '';

  buildPhase = ''
    runHook preBuild

    # From api.sh
    ${lib.getExe frama-c-bin} -server-tsc src

    # Run configure.js and sandboxer.js
    make pkg

    # From src/dome/template/makefile:103
    cp ./src/dome/template/react-virtualized.hacked.onScroll.js \
      ./node_modules/react-virtualized/dist/es/WindowScroller/utils/onScroll.js

    DOME=./src/dome DOME_ENV=app yarn --offline run build

    # Workaround for Darwin
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    yarn --offline electron-builder --dir \
      -c.electronDist=electron-dist \
      -c.electronVersion=${electron.version}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir -p "$out/share/lib/frama-c-gui"
    cp -r dist/*-unpacked/{locales,resources{,.pak}} "$out/share/lib/frama-c-gui"

    install -Dm444 static/icon.png $out/share/icons/hicolor/512x512/apps/frama-c-gui.png

    makeWrapper '${electron}/bin/electron' "$out/bin/frama-c-gui" \
      --add-flags "$out/share/lib/frama-c-gui/resources/app.asar" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags "--no-sandbox" \
      --inherit-argv0
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    cp -r dist/mac*/'Frama-C GUI.app' "$out/Applications/Frama-C GUI.app"
    makeWrapper "$out/Applications/Frama-C GUI.app/Contents/MacOS/Frama-C GUI" "$out/bin/frama-c-gui"
  ''
  + ''
    runHook postInstall
  '';

  desktopItems = lib.optional stdenv.hostPlatform.isLinux (makeDesktopItem {
    name = "frama-c-gui";
    exec = "frama-c-gui";
    icon = "frama-c-gui";
    desktopName = "Frama-C GUI";
    genericName = "Frama-C's GUI";
    comment = finalAttrs.meta.description;
    categories = [ "Development" ];
    startupWMClass = "Frama-C GUI";
  });

  meta = {
    description = "Graphical User Interface for Frama-C";
    longDescription = ''
      Ivette is the Graphical User Interface (GUI) of Frama-C. It
      enables exploring code, augmented with several navigation tools
      and highlighting modes; it allows launching, parametrizing and
      visualizing analyses; and it allows combining them seamlessly,
      taking full advantage of the multi-paradigm approach.
    '';
    homepage = "https://www.frama-c.com/html/ivette.html";
    license = lib.licenses.lgpl21;
    maintainers = with lib.maintainers; [
      luc65r
    ];
    platforms = lib.platforms.unix;
    mainProgram = "frama-c-gui";
  };
})
