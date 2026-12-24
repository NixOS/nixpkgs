{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  makeDesktopItem,
  darwin,
  pnpmConfigHook,
  makeWrapper,
  removeReferencesTo,
  copyDesktopItems,
  pnpm_11_latest,
  nodejs,
  electron_43,
  resvg,
  libicns,
  zip,
  nix-update-script,
}:
let
  electron = electron_43;
  stdenv = stdenvNoCC;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "stoat-desktop";
  version = "1.6.0";

  src = fetchFromGitHub {
    owner = "stoatchat";
    repo = "for-desktop";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-WqoEk/tLoxWU2ofyJ3o14XY2lqdBZpHPMKfZ9AI5dEE=";
  };

  postPatch = ''
    # Disable auto-updates
    sed -i '/updateElectronApp([^)]*)/d' src/main.ts

    # `@electron/fuses` tries to run `codesign` and fails, ad-hoc signing is
    # done by autoSignDarwinBinariesHook instead
    substituteInPlace forge.config.ts \
      --replace-fail "version: FuseVersion.V1," "version: FuseVersion.V1, resetAdHocDarwinSignature: false,"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Compiling the Icon Composer bundle needs actool from Xcode 26, which is
    # unavailable in the sandbox. @electron/packager falls back to the icns
    # variant of the same basename, so render one from the svg instead.
    for size in 16 32 128 256 512; do
      resvg --width "$size" --height "$size" assets/desktop/icon.svg "icon-$size.png"
    done
    png2icns assets/desktop/icon.icns icon-*.png
    rm -r assets/desktop/icon.icon icon-*.png
  '';

  strictDeps = true;
  __structuredAttrs = true;
  doCheck = true;

  nativeBuildInputs = [
    pnpmConfigHook
    removeReferencesTo
    makeWrapper
    nodejs
    pnpm_11_latest
    zip
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
    resvg
    libicns
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    fetcherVersion = 4;
    pnpm = pnpm_11_latest;
    hash = "sha256-DvSlM26E2Bbv7cwchxeh3QbAaSx2D+8V0hAh7Eb2/Aw=";
  };

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  # electron-forge's console output is squeezed into one narrow column if unset
  env.CI = "1";

  buildPhase = ''
    runHook preBuild

    export npm_config_nodedir=${electron.headers}

    # override the detected electron version
    substituteInPlace node_modules/@electron-forge/core-utils/dist/electron-version.js \
      --replace-fail "return version" "return '${electron.version}'"

    # create the electron archive to be used by electron-packager
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    pushd electron-dist
    zip -0Xqr ../electron.zip .
    popd

    rm -r electron-dist

    # force @electron/packager to use our electron instead of downloading it
    substituteInPlace node_modules/@electron/packager/dist/packager.js \
      --replace-fail "await this.getElectronZipPath(downloadOpts)" "'$(pwd)/electron.zip'"


    pnpm make \
      --arch "${stdenv.hostPlatform.node.arch}" \
      --platform "${stdenv.hostPlatform.node.platform}" \
      --targets "@electron-forge/maker-zip"

    runHook postBuild
  '';

  installPhase = lib.concatStringsSep "\n" [
    "runHook preInstall"
    (lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm444 "assets/desktop/icon.svg" "$out/share/icons/hicolor/scalable/apps/stoat-desktop.svg"

      # remove references to nodejs
      find out/*/resources/app/node_modules -type f -executable -exec remove-references-to -t ${nodejs} '{}' \;

      mkdir -p "$out/share/stoat-desktop"
      cp -r out/*/resources{,.pak} "$out/share/stoat-desktop"

      makeWrapper ${lib.getExe electron} "$out/bin/stoat-desktop" \
        --add-flag $out/share/stoat-desktop/resources/app.asar \
        --set ELECTRON_FORCE_IS_PACKAGED 1 \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
        --inherit-argv0
    '')
    (lib.optionalString stdenv.hostPlatform.isDarwin ''
      # electron-forge already produces a complete application bundle
      mkdir -p "$out/Applications" "$out/bin"
      cp -r out/*/Stoat.app "$out/Applications/"

      makeWrapper "$out/Applications/Stoat.app/Contents/MacOS/stoat-desktop" "$out/bin/stoat-desktop" \
        --set ELECTRON_FORCE_IS_PACKAGED 1 \
        --inherit-argv0
    '')
    "runHook postInstall"
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "Stoat";
      exec = "${finalAttrs.meta.mainProgram} %u";
      icon = "${finalAttrs.meta.mainProgram}";
      desktopName = "Stoat";
      genericName = "Chat Client";
      categories = [
        "Network"
        "Chat"
        "InstantMessaging"
      ];
      startupNotify = false;
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open source user-first chat platform";
    homepage = "https://stoat.chat/";
    changelog = "https://github.com/stoatchat/for-desktop/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      v3rm1n0
      RossSmyth
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "stoat-desktop";
  };
})
