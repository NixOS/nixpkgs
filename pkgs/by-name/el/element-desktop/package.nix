{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  makeDesktopItem,
  nodejs,
  electron_45,
  element-web,
  callPackage,
  typescript_7,
  node-gyp,
  python3,
  tsx,
  sqlcipher,
  # command line arguments which are always set
  commandLineArgs ? "",
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_12,
  faketty,
  asar,
  copyDesktopItems,
  darwin,
  actool,
  re-plistbuddy,
}:

let
  pnpm = pnpm_12;
  electron = electron_45;
  seshat = callPackage ./seshat { };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "element-desktop";
  version = "1.12.38";

  src = fetchFromGitHub {
    owner = "element-hq";
    repo = "element-web";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DHb5ThUo1yUPgeiGvjo1Z6jqDzQ0sJtgzr08o473l0M=";
  };

  pnpmDeps = fetchPnpmDeps {
    pname = "element";
    inherit (finalAttrs)
      version
      src
      ;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-b1z7NrRVdyyUsBjPDZevefWqM9E3ftoRogsJCmTMrQE=";
  };

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    NX_DAEMON = "false";
  };

  nativeBuildInputs = [
    asar
    copyDesktopItems
    nodejs
    makeWrapper
    typescript_7
    pnpm
    pnpmConfigHook
    tsx
    faketty
    node-gyp
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
    actool
    re-plistbuddy # plutil for the upstream ASAR integrity check
  ];

  inherit seshat;

  postPatch = ''
    cd apps/desktop

    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    # `@electron/fuses` tries to run `codesign` and fails. Disable and use autoSignDarwinBinariesHook instead
    substituteInPlace ./electron-builder.ts \
      --replace-fail "resetAdHocDarwinSignature:" "// resetAdHocDarwinSignature:"
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''

    # Need to disable asar integrity check to copy in native seshat files, see postBuild phase
    substituteInPlace ./electron-builder.ts \
      --replace-fail "enableEmbeddedAsarIntegrityValidation: true" "enableEmbeddedAsarIntegrityValidation: false"
  ''
  + ''

    cd ../../
  '';

  preBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
    patchShebangs apps/*/node_modules/.bin packages/*/node_modules/.bin

    # Replace the native module before electron-builder records the ASAR hashes in Info.plist.
    (
      cd apps/desktop
      binary=$(node -p "require.resolve('@matrix-org/seshat-darwin-' + process.arch, {
        paths: [require.resolve('@matrix-org/seshat')]
      })")
      cp --remove-destination "$seshat/index.node" "$binary"
    )
  '';

  # faketty is required to work around a bug in nx.
  # See: https://github.com/nrwl/nx/issues/22445
  buildPhase = ''
    runHook preBuild

    # to prevent node-gyp from trying to download electron-headers
    export npm_config_nodedir="${electron.headers}"

    export VERSION=${finalAttrs.version}

    # Not used here because we link element-web in installPhase, but electron-builder throws an error if it is not present
    asar p ${element-web} apps/desktop/webapp.asar

    faketty pnpm -C apps/desktop exec nx build:ts --outputStyle=static
    faketty pnpm -C apps/desktop exec nx build:res --outputStyle=static
    pnpm -C apps/desktop exec electron-builder --dir -c.electronDist=electron-dist -c.electronVersion=${electron.version} -c.mac.identity=null

    cd apps/desktop
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''

    # relative path to app.asar differs on Linux and MacOS
    packed=$(find ./dist -name app.asar)
    asar extract "$packed" tmp-app

    # linking here leads to Error: tmp-app/node_modules/matrix-seshat: file ... links out of the package
    cp -r $seshat tmp-app/node_modules/matrix-seshat

    asar pack tmp-app "$packed"
  ''
  + ''

    # element-web is linked into the output during installPhase.
    find ./dist -name webapp.asar -delete

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p "$out/Applications" "$out/bin"
    mv dist/mac*/Element.app "$out/Applications"

    ln -s '${element-web}' "$out/Applications/Element.app/Contents/Resources/webapp"

    wrapProgram "$out/Applications/Element.app/Contents/MacOS/Element" \
      --add-flags ${lib.escapeShellArg commandLineArgs}

    makeWrapper "$out/Applications/Element.app/Contents/MacOS/Element" "$out/bin/element-desktop"
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    mkdir -p "$out/bin" "$out/share"

    cp -a dist/*-unpacked/resources $out/share/element

    ln -s '${element-web}' "$out/share/element/webapp"

    # icon, used in makeDesktopItem
    mkdir -p "$out/share/icons/hicolor/512x512/apps"
    ln -s "$out/share/element/build/icon.png" "$out/share/icons/hicolor/512x512/apps/element.png"

    # executable wrapper
    makeWrapper '${lib.getExe electron}' "$out/bin/element-desktop" \
      --add-flags "$out/share/element/app.asar" \
      --set LD_PRELOAD ${sqlcipher}/lib/libsqlcipher.so \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags ${lib.escapeShellArg commandLineArgs}
  ''
  + ''
    runHook postInstall
  '';

  # The desktop item properties should be kept in sync with data from upstream:
  # https://github.com/element-hq/element-web/blob/develop/apps/desktop/package.json
  desktopItems = [
    (makeDesktopItem {
      name = "element-desktop";
      exec = "element-desktop %u";
      icon = "element";
      desktopName = "Element";
      genericName = "Matrix Client";
      comment = finalAttrs.meta.description;
      categories = [
        "Network"
        "InstantMessaging"
        "Chat"
      ];
      startupWMClass = "Element";
      mimeTypes = [
        "x-scheme-handler/element"
        "x-scheme-handler/io.element.desktop"
      ];
    })
  ];

  stripDebugList = lib.optionals stdenv.hostPlatform.isDarwin [
    "Applications/Element.app/Contents/MacOS"
  ];

  meta = {
    description = "Matrix client for desktop";
    homepage = "https://element.io/";
    changelog = "https://github.com/element-hq/element-web/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.agpl3Plus;
    teams = [ lib.teams.matrix ];
    inherit (electron.meta) platforms;
    mainProgram = "element-desktop";
  };
})
