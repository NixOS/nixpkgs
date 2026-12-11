{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  fetchNpmDeps,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  python3,
  perl,
  electron_43,
  dolphin-emu-slippi,
  slippi-ishiiruka,
  slippi-ishiiruka-playback,
  nix-update-script,
  darwin,
}:

let
  # Defaults for system-dolphin.patch. Compiled into the app rather than set by a
  # wrapper so they also apply when macOS starts it from Finder; the environment
  # still overrides them. Ishiiruka only builds for x86_64-linux (upstream's macOS
  # build is Intel-only), so elsewhere the launcher downloads it as upstream does.
  dolphinDefaults = {
    SLIPPI_LAUNCHER_DISABLE_UPDATES = "1";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isLinux {
    SLIPPI_NETPLAY_DOLPHIN_PATH = lib.getExe slippi-ishiiruka;
    SLIPPI_NETPLAY_DOLPHIN_SYS_DIR = "${slippi-ishiiruka}/share/slippi-ishiiruka/sys";
    SLIPPI_NETPLAY_BETA_DOLPHIN_PATH = lib.getExe dolphin-emu-slippi;
    SLIPPI_NETPLAY_BETA_DOLPHIN_SYS_DIR = "${dolphin-emu-slippi}/share/slippi-dolphin/sys";
    SLIPPI_PLAYBACK_DOLPHIN_PATH = lib.getExe slippi-ishiiruka-playback;
    SLIPPI_PLAYBACK_DOLPHIN_SYS_DIR = "${slippi-ishiiruka-playback}/share/slippi-ishiiruka-playback/sys";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin (
    let
      app = "${dolphin-emu-slippi}/Applications/Slippi_Dolphin.app";
    in
    {
      SLIPPI_NETPLAY_BETA_DOLPHIN_PATH = "${app}/Contents/MacOS/Slippi_Dolphin";
      SLIPPI_NETPLAY_BETA_DOLPHIN_SYS_DIR = "${app}/Contents/Resources/Sys";
    }
  );
in
buildNpmPackage (finalAttrs: {
  pname = "slippi-launcher";
  version = "2.15.2";

  src = fetchFromGitHub {
    owner = "project-slippi";
    repo = "slippi-launcher";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0JNxMaRihgm7cthRaWX4lY4fRBfn7/aIpjwOH25pD0A=";
  };

  patches = [
    # better-sqlite3 11.x doesn't build against the V8 in any electron still in nixpkgs;
    # 12.x is a drop-in replacement with the same dependency tree.
    ./better-sqlite3-12.patch
    # Read build-time config from the environment instead of a .env file.
    ./build-config-from-env.patch
    # Use the Dolphins given by SLIPPI_*_DOLPHIN_{PATH,SYS_DIR} instead of downloading
    # and updating them, and honour SLIPPI_LAUNCHER_DISABLE_UPDATES; see dolphinDefaults.
    ./system-dolphin.patch
  ];

  npmDepsHash = "sha256-7Map5OloU9RGQa4hASsQzTLF6Z9Oo1uzjHW5S/reHQA=";

  # Native deps (better-sqlite3) live in a second lockfile, electron-react-boilerplate style.
  extraNpmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-app-npm-deps";
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/release/app";
    patches = [ ./better-sqlite3-12.patch ];
    patchFlags = [ "-p3" ];
    hash = "sha256-bS0Utqpgbm+Ts+D+uYkq/iu4gpTeojeikYjzipmr6/4=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  makeCacheWritable = true;

  # Root postinstall only does native-dep linting, electron-builder install-app-deps
  # and a dev-only DLL bundle; release/app is handled in preBuild.
  npmFlags = [ "--ignore-scripts" ];
  npmRebuildFlags = [ "--ignore-scripts" ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    NODE_OPTIONS = "--max-old-space-size=6144";

    # Upstream supplies these from a CI secret. They are public client identifiers
    # shipped in every official release; without them login and Dolphin updates fail.
    FIREBASE_API_KEY = "AIzaSyAuQqc_wgqcUu3FqrICEPZ9Av_hPxMR_i4";
    FIREBASE_AUTH_DOMAIN = "slippi.firebaseapp.com";
    FIREBASE_DATABASE_URL = "https://slippi.firebaseio.com";
    FIREBASE_PROJECT_ID = "slippi";
    FIREBASE_STORAGE_BUCKET = "slippi.appspot.com";
    FIREBASE_MESSAGING_SENDER_ID = "101358986051";
    FIREBASE_APP_ID = "1:101358986051:web:1e361ce2a76dfd1b0f85f6";
    FIREBASE_MEASUREMENT_ID = "G-VNB1EB87Y2";
    SLIPPI_WS_SERVER = "ws://broadcast-dot-slippi.uc.r.appspot.com/";
    SLIPPI_GRAPHQL_ENDPOINT = "https://internal.slippi.gg/graphql";
  };

  nativeBuildInputs = [
    makeWrapper
    python3 # node-gyp
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ copyDesktopItems ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
    perl # bufferutil's binding.gyp probes the clang version with it
  ];

  postPatch = ''
    # No .git in the source tarball, and keep the build reproducible.
    substituteInPlace .erb/configs/webpack.config.base.ts \
      --replace-fail 'execSync("git rev-parse --short HEAD").toString().trim()' '"v${finalAttrs.version}"' \
      --replace-fail 'new Date().toISOString()' 'new Date(Number(process.env.SOURCE_DATE_EPOCH) * 1000).toISOString()'

    # process.resourcesPath points at nixpkgs electron's own resources when we
    # run app.asar through it; resolve relative to the asar instead.
    substituteInPlace src/main/util.ts \
      --replace-fail 'path.join(process.resourcesPath, "assets")' 'path.join(path.dirname(app.getAppPath()), "assets")'

    # First import of the main process, so it runs before anything reads them.
    cat > src/main/nixpkgs_defaults.ts <<'EOF'
    ${lib.concatMapAttrsStringSep "\n" (
      name: value: "process.env.${name} ??= ${builtins.toJSON value};"
    ) dolphinDefaults}
    EOF
    sed -i '1i import "./nixpkgs_defaults";' src/main/main.ts
  '';

  preBuild = ''
    pushd release/app

    rm -r "$npm_config_cache"
    npmDeps="$extraNpmDeps" npmConfigHook

    # Build native addons (better-sqlite3, bufferutil, utf-8-validate) against
    # electron's headers instead of using/fetching prebuilt binaries.
    find node_modules -name prebuilds -type d -prune -exec rm -rf {} +
    export npm_config_nodedir=${electron_43.headers}
    export npm_config_build_from_source=true
    npm rebuild

    popd

    # link-modules.ts
    ln -s ../release/app/node_modules src/node_modules
  '';

  postBuild = ''
    cp -r ${electron_43.dist} electron-dist
    chmod -R u+w electron-dist

    npm exec electron-builder -- \
      --dir \
      --publish never \
      -c.electronDist=electron-dist \
      -c.electronVersion=${electron_43.version} \
      -c.npmRebuild=false \
      ${lib.optionalString stdenv.hostPlatform.isDarwin ''
        -c.mac.identity=null \
        -c.mac.target=dir \
        ${if stdenv.hostPlatform.isAarch64 then "--arm64" else "--x64"} \
      ''}
  '';

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir -p $out/share/slippi-launcher
    cp -r release/build/*-unpacked/resources $out/share/slippi-launcher/

    for icon in assets/icons/*.png; do
      install -Dm644 "$icon" \
        $out/share/icons/hicolor/$(basename "$icon" .png)/apps/slippi-launcher.png
    done

    makeWrapper ${lib.getExe electron_43} $out/bin/slippi-launcher \
      --add-flags $out/share/slippi-launcher/resources/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --set-default ELECTRON_IS_DEV 0 \
      --inherit-argv0
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/{Applications,bin}
    cp -r release/build/mac*/"Slippi Launcher.app" $out/Applications/
    makeWrapper "$out/Applications/Slippi Launcher.app/Contents/MacOS/Slippi Launcher" \
      $out/bin/slippi-launcher
  ''
  + ''
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "slippi-launcher";
      desktopName = "Slippi Launcher";
      comment = "Launch Slippi Online, browse and watch saved replays";
      exec = "slippi-launcher %U";
      icon = "slippi-launcher";
      startupWMClass = "Slippi Launcher";
      mimeTypes = [ "x-scheme-handler/slippi" ];
      categories = [ "Game" ];
    })
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--custom-dep"
      "extraNpmDeps"
    ];
  };

  meta = {
    description = "Launcher for Slippi Online and Super Smash Bros. Melee replays";
    longDescription = ''
      The Slippi Launcher is a one stop shop for everything Slippi related:
      playing Slippi Online, launching and analyzing replays, and more.

      This package does not update itself, and runs the Slippi Dolphins from
      nixpkgs instead of downloading them: all of them on Linux, and the beta
      netplay Dolphin on macOS, where upstream's Intel-only Ishiiruka builds
      for stable netplay and playback are still downloaded.
    '';
    homepage = "https://slippi.gg";
    downloadPage = "https://github.com/project-slippi/slippi-launcher";
    changelog = "https://github.com/project-slippi/slippi-launcher/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ mistyttm ];
    teams = with lib.teams; [ gaming ];
    mainProgram = "slippi-launcher";
    platforms = [ "x86_64-linux" ] ++ lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
