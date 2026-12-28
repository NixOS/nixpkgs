{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  android-tools,
  copyDesktopItems,
  electron_45,
  glib,
  imagemagick,
  jq,
  makeDesktopItem,
  makeWrapper,
  nix-update-script,
  nodejs_26,
  pnpmBuildHook,
  pnpmConfigHook,
  pnpm_12,
  steam-run-free,
  xdg-utils,
  # Provides adb for Quest support, package will download binary if this is disabled
  withAndroidTools ? true,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "encore";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "ScoreSaber";
    repo = "encore";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QZgCY/URVAb0Zp0roEp6R9YeLNqP3GbcAGMYkk+t8qk=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  pnpmWorkspaces = [ "encore" ];

  # `:peer` override selectors need pnpm >= 12.28. This one only affects
  # electron-builder's Windows target, which is not used here.
  prePnpmInstall = ''
    sed -i '/electron-builder-squirrel-windows:peer/d' pnpm-workspace.yaml pnpm-lock.yaml
  '';

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      prePnpmInstall
      ;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    hash = "sha256-dLBeD2VN5vv57C3ihQx/1rw4i5iuBJstqstAas6kM6o=";
  };

  nativeBuildInputs = [
    copyDesktopItems
    imagemagick
    jq
    makeWrapper
    nodejs_26
    pnpm_12
    pnpmBuildHook
    pnpmConfigHook
  ];

  # Upstream expects to be its own Electron executable, with the watchdog in
  # Electron's resources directory. Neither holds when wrapping Electron.
  postPatch = ''
    substituteInPlace apps/main/src/modules/launch/main/launch-watchdog.ts \
      --replace-fail "join(process.resourcesPath, fileName)" "'$out/share/encore/encore-watchdog'" \
      --replace-fail "process.env.APPIMAGE ?? app.getPath('exe')" "'$out/bin/encore'"
    substituteInPlace apps/main/src/modules/shortcuts/main/shortcut-runtime.ts \
      --replace-fail "process.env.APPIMAGE ?? app.getPath('exe')" "'$out/bin/encore'"
    # Written to an autostart entry, so avoid a store path that goes stale
    substituteInPlace apps/main/src/main.ts \
      --replace-fail "process.env.APPIMAGE ?? process.execPath" "'encore'"
    substituteInPlace apps/main/src/modules/quest/main/quest-bluetooth-recovery.ts \
      --replace-fail "/usr/bin/gdbus" "${lib.getExe' glib "gdbus"}"
  '';

  postBuild = ''
    pnpm --filter=encore run build:watchdog
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/encore
    cp -r apps/main/out $out/share/encore/out
    install -Dm755 apps/main/build/watchdog/encore-watchdog -t $out/share/encore

    # Upstream only sets the version in its release workflow
    jq --arg version "$version" '.version = $version' apps/main/package.json \
      > $out/share/encore/package.json

    mkdir -p $out/share/icons/hicolor/512x512/apps
    magick assets/encore-icon-padded.png -resize 512x512 \
      $out/share/icons/hicolor/512x512/apps/encore.png

    makeWrapper ${lib.getExe electron_45} $out/bin/encore \
      --add-flags $out/share/encore \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --suffix PATH : ${
        lib.makeBinPath (
          [
            glib # gdbus
            xdg-utils
            steam-run-free
          ]
          ++ lib.optional withAndroidTools android-tools
        )
      } \
      --inherit-argv0

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      # Must match `desktopName` in package.json
      name = "com.scoresaber.encore";
      desktopName = "Encore";
      comment = "Manage Beat Saber installs, mods and content";
      exec = "encore %U";
      icon = "encore";
      startupWMClass = "encore";
      categories = [ "Utility" ];
      keywords = [
        "beat saber"
        "mods"
        "maps"
        "playlists"
      ];
      mimeTypes = [
        "x-scheme-handler/encore"
        "x-scheme-handler/beatsaver"
        "x-scheme-handler/web+bsmap"
        "x-scheme-handler/modelsaber"
        "x-scheme-handler/bsplaylist"
      ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Desktop companion for managing Beat Saber installs, mods and other user generated content";
    homepage = "https://encore.scoresaber.com";
    downloadPage = "https://github.com/ScoreSaber/encore";
    changelog = "https://github.com/ScoreSaber/encore/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ mistyttm ];
    teams = with lib.teams; [ xr ];
    mainProgram = "encore";
    platforms = lib.platforms.linux;
  };
})
