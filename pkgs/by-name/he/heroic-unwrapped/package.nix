{
  lib,
  stdenv,
  fetchFromGitHub,
  aurelia,
  butler,
  callPackage,
  comet-gog,
  desktop-file-utils,
  electron_45,
  fetchPnpmDeps,
  gogdl,
  legendary-gl,
  makeWrapper,
  nile,
  nix-update-script,
  nodejs,
  pnpmConfigHook,
  pnpm_12,
  umu-launcher,
  versionCheckHook,
  vulkan-helper,
  writableTmpDirAsHomeHook,
}:

let
  appId = "com.heroicgameslauncher.hgl";
  # Electron updates can break Heroic, so try to use same version as upstream.
  # If the used electron version is higher than upstream's then the node-abi package might need to be updated
  # Electron version: devDependencies.electron in upstream package.json
  electron = electron_45;
  epic-integration = callPackage ./epic-integration.nix { };
  resourcesDir =
    if stdenv.hostPlatform.isDarwin then
      "$out/Applications/Heroic.app/Contents/Resources"
    else
      "$out/share/heroic/resources";
  helpersDir = "${resourcesDir}/app.asar.unpacked/build/bin";
  # Helper versions: RELEASE_TAGS in upstream meta/downloadHelperBinaries.ts
  nativeHelpers = lib.concatMapStringsSep " " lib.getExe (
    [
      aurelia
      butler
      comet-gog
      gogdl
      legendary-gl
      nile
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ vulkan-helper ]
  );
  # Heroic looks up helpers by Node's arch (x64, arm64) and platform (linux, darwin) names.
  nativeHelpersDir = "${helpersDir}/${stdenv.hostPlatform.node.arch}/${stdenv.hostPlatform.node.platform}";
  # Pinned, because our FODs are not guaranteed to be stable between major versions.
  pnpm = pnpm_12;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "heroic-unwrapped";
  version = "3.0.0-beta.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Heroic-Games-Launcher";
    repo = "HeroicGamesLauncher";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lhNjsCrr6c1ZuPNq+MdnAkpQbKgCQFEYC95kaPV94us=";
  };

  patches = [
    # Make Heroic create Steam shortcuts (to non-steam games) with the correct path to heroic.
    ./fix-non-steam-shortcuts.patch
    ./fix-notification-name.patch
    ./disable-update-check.patch
  ];

  postPatch = ''
    # Our helpers are added after packing, so they aren't in the asar's file list.
    # Look for them on disk, or Heroic falls back to the x64 directory on arm64.
    substituteInPlace src/backend/utils.ts \
      --replace-fail "existsSync(archSpecificPath)" "existsSync(fixAsarPath(archSpecificPath))"
    # GNU arch from coreutils doesn't have -x86_64, so Rosetta is never found if it comes first in PATH.
    substituteInPlace src/backend/utils.ts \
      --replace-fail "'arch -x86_64" "'/usr/bin/arch -x86_64"
    substituteInPlace src/frontend/screens/Game/GameSubMenu/__tests__/GameSubMenu.test.tsx \
      --replace-fail "frontend/helpers/steamPrefix" "common/steamPrefix"
    substituteInPlace src/frontend/screens/Settings/sections/LogSettings/__tests__/LogSettings.test.tsx \
      --replace-fail "sideloadedLibrary: []" "humbleBundle: { library: [] }, sideloadedLibrary: []"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # These expect Flatpak Steam and Proton, which only exist on Linux
    rm src/backend/__tests__/config_steam_path.test.ts
    rm src/backend/wine/manager/__tests__/architecture.test.ts
  '';

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ desktop-file-utils ];

  # Stop the electron npm package from downloading its binary; we use nixpkgs' electron.
  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  buildPhase = ''
    runHook preBuild

    # electronDist needs to be writable on darwin
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    pnpm --offline build
    # npmRebuild: Heroic has no native modules, so skip rebuilding them for electron.
    pnpm --offline electron-builder \
      --dir \
      -c.electronDist=electron-dist \
      -c.electronVersion=${electron.version} \
      -c.extraMetadata.desktopName=${appId}.desktop \
      -c.npmRebuild=false \
      -c.mac.identity=null

    runHook postBuild
  '';

  doCheck = true;
  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  checkPhase = ''
    runHook preCheck

    # Tests create directories two levels above tmpdir(), so use the hook's nested $HOME.
    export TMPDIR="$HOME"
    pnpm --offline test:ci

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    # Skip default_app.asar and app-update.yml; unused with nixpkgs' electron.
    mkdir -p ${resourcesDir}
    cp -r dist/*-unpacked/resources/app.asar{,.unpacked} ${resourcesDir}
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    cp -r dist/mac*/Heroic.app $out/Applications
  ''
  + ''

    runHook postInstall
  '';

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      # Upstream's desktop file targets the Flatpak's heroic-run wrapper.
      desktop-file-install --dir $out/share/applications \
        --set-key=Exec --set-value="heroic %u" \
        --set-key=StartupWMClass --set-value=${appId} \
        flatpak/${appId}.desktop
      for icon in public/icons/*.png; do
        install -Dm644 $icon $out/share/icons/hicolor/$(basename $icon .png)/apps/${appId}.png
      done

      # The source bundles a prebuilt vulkan-helper for Linux, use ours instead.
      rm -r ${helpersDir}
    ''
    + ''
      install -d ${nativeHelpersDir} ${helpersDir}/x64/win32
      ln -st ${nativeHelpersDir} ${nativeHelpers}

      # Copied, not symlinked, so Windows programs under Wine/Proton aren't confused.
      cp -t ${helpersDir}/x64/win32 \
        ${comet-gog.dummy-service}/GalaxyCommunication.exe \
        ${epic-integration}/EpicGamesLauncher.exe

      makeWrapper ${
        if stdenv.hostPlatform.isDarwin then
          "$out/Applications/Heroic.app/Contents/MacOS/Heroic"
        else
          lib.getExe electron
      } $out/bin/heroic "''${makeWrapperArgs[@]}"
    '';

  # Electron aborts in the darwin build sandbox
  doInstallCheck = stdenv.hostPlatform.isLinux;
  nativeInstallCheckInputs = [ versionCheckHook ];

  makeWrapperArgs = [
    "--inherit-argv0"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--set"
    "ELECTRON_FORCE_IS_PACKAGED"
    "1"
    "--add-flags"
    "${placeholder "out"}/share/heroic/resources/app.asar"
    "--add-flags"
    # Electron >= 38 runs natively on Wayland by default, so don't gate on NIXOS_OZONE_WL.
    "\${WAYLAND_DISPLAY:+--enable-features=WaylandWindowDecorations --enable-wayland-ime=true}"
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [ umu-launcher ])
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;

    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-BtIjpg2H+CqvaL/T9O0uCx+wn2ZSGmXJQ9NxdrJIOfQ=";
  };

  passthru = {
    inherit epic-integration;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Native GOG, Epic, and Amazon Games Launcher for Linux, Windows and Mac";
    homepage = "https://heroicgameslauncher.com/";
    changelog = "https://github.com/Heroic-Games-Launcher/HeroicGamesLauncher/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      tomasajt
      iedame
      keenanweaver
      DieracDelta
      baksa
    ];
    platforms = lib.platforms.linux ++ [ "aarch64-darwin" ];
    mainProgram = "heroic";
  };
})
