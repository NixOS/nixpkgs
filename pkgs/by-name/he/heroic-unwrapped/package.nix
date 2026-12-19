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
  helpersDir = "$out/share/heroic/resources/app.asar.unpacked/build/bin";
  # Helper versions: RELEASE_TAGS in upstream meta/downloadHelperBinaries.ts
  linuxHelpers = lib.concatMapStringsSep " " lib.getExe [
    aurelia
    butler
    comet-gog
    gogdl
    legendary-gl
    nile
    vulkan-helper
  ];
  # Heroic looks up helpers by Node's arch name (x64, arm64).
  linuxHelpersDir = "${helpersDir}/${stdenv.hostPlatform.node.arch}/linux";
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
    substituteInPlace src/frontend/screens/Game/GameSubMenu/__tests__/GameSubMenu.test.tsx \
      --replace-fail "frontend/helpers/steamPrefix" "common/steamPrefix"
    substituteInPlace src/frontend/screens/Settings/sections/LogSettings/__tests__/LogSettings.test.tsx \
      --replace-fail "sideloadedLibrary: []" "humbleBundle: { library: [] }, sideloadedLibrary: []"
  '';

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm
    makeWrapper
    desktop-file-utils
  ];

  # Stop the electron npm package from downloading its binary; we use nixpkgs' electron.
  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  buildPhase = ''
    runHook preBuild

    pnpm --offline build
    # npmRebuild: Heroic has no native modules, so skip rebuilding them for electron.
    pnpm --offline electron-builder \
      --dir \
      -c.electronDist=${electron.dist} \
      -c.electronVersion=${electron.version} \
      -c.extraMetadata.desktopName=${appId}.desktop \
      -c.npmRebuild=false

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

    # Skip default_app.asar and app-update.yml; unused with nixpkgs' electron.
    mkdir -p $out/share/heroic/resources
    cp -r dist/*-unpacked/resources/app.asar{,.unpacked} $out/share/heroic/resources

    runHook postInstall
  '';

  postInstall = ''
    # Upstream's desktop file targets the Flatpak's heroic-run wrapper.
    desktop-file-install --dir $out/share/applications \
      --set-key=Exec --set-value="heroic %u" \
      --set-key=StartupWMClass --set-value=${appId} \
      flatpak/${appId}.desktop
    for icon in public/icons/*.png; do
      install -Dm644 $icon $out/share/icons/hicolor/$(basename $icon .png)/apps/${appId}.png
    done

    # Replace the bundled helper binaries with ours.
    rm -r ${helpersDir}
    install -d ${linuxHelpersDir} ${helpersDir}/x64/win32
    ln -st ${linuxHelpersDir} ${linuxHelpers}

    # Copied, not symlinked, so Windows programs under Wine/Proton aren't confused.
    cp -t ${helpersDir}/x64/win32 \
      ${comet-gog.dummy-service}/GalaxyCommunication.exe \
      ${epic-integration}/EpicGamesLauncher.exe

    makeWrapper ${lib.getExe electron} $out/bin/heroic "''${makeWrapperArgs[@]}"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  makeWrapperArgs = [
    "--inherit-argv0"
    "--set"
    "ELECTRON_FORCE_IS_PACKAGED"
    "1"
    "--add-flags"
    "${placeholder "out"}/share/heroic/resources/app.asar"
    "--add-flags"
    # Electron >= 38 runs natively on Wayland by default, so don't gate on NIXOS_OZONE_WL.
    "\${WAYLAND_DISPLAY:+--enable-features=WaylandWindowDecorations --enable-wayland-ime=true}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [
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
    # Heroic may work on nix-darwin, but it needs a dedicated maintainer for the platform.
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    mainProgram = "heroic";
  };
})
