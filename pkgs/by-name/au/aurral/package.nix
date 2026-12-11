{
  lib,
  stdenv,
  fetchPnpmDeps,
  pnpm_12,
  pnpmConfigHook,
  cloudflared,
  procps,
  fetchFromGitHub,
  gitMinimal,
  patchelf,
  cacert,
  nix-update-script,
  nodejs_26,
  sqlite,
  ffmpeg,
  yt-dlp,
  jemalloc,
  runtimeShell,
  makeFontsConf,
  noto-fonts-color-emoji,
  dejavu_fonts,
  nixosTests,
}:

let
  pnpm = pnpm_12.override { nodejs-slim = nodejs_26; };
  # Upstream pins a Node minor release, but Nixpkgs tracks the latest Node 26.
  relaxNodeVersion = ''
    substituteInPlace package.json \
      --replace-fail '"node": "26.13.x"' '"node": "26.x"'
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "aurral";
  version = "3.3.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "lklynet";
    repo = "aurral";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h4NAuIJuEVSEJH/4t0CnRVOrLuQy/mqDdp+lOABPm7w=";
  };

  postPatch = relaxNodeVersion + ''
    # These executable fixtures are generated from strings during the tests.
    substituteInPlace .tests/download/managed-slskd.test.ts \
      --replace-fail '#!/usr/bin/env node' '#!${lib.getExe nodejs_26}'
  '';

  # The server does not need Electron or the desktop application's installers.
  pnpmWorkspaces = [ "!aurral-desktop" ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
    postPatch = relaxNodeVersion;
    fetcherVersion = 5;
    hash = "sha256-Y+M9HQ3n5dkLMdzDGlrurSPCCME0QXSXcrt8NGqjEBg=";
  };

  nativeBuildInputs = [
    nodejs_26
    pnpm
    pnpmConfigHook
  ];

  buildPhase = ''
    runHook preBuild
    pnpm --filter='!aurral-desktop' rebuild
    pnpm --filter aurral-frontend run build
    pnpm run build:backend
    runHook postBuild
  '';

  env.VITE_APP_VERSION = finalAttrs.version;
  # Prevent scripts from fetching the omitted desktop dependencies.
  env.pnpm_config_verify_deps_before_run = "false";
  env.LD_LIBRARY_PATH = lib.makeLibraryPath [ sqlite ];
  env.FONTCONFIG_FILE = makeFontsConf {
    fontDirectories = [
      noto-fonts-color-emoji
      dejavu_fonts
    ];
  };

  doCheck = true;
  nativeCheckInputs = [
    ffmpeg
    gitMinimal
    patchelf
    procps
  ];
  checkPhase = ''
    runHook preCheck
    # The Hub tests start Cloudflare's prebuilt workerd to provide a local D1 database.
    patchelf --set-interpreter ${stdenv.cc.bintools.dynamicLinker} \
      --set-rpath ${lib.makeLibraryPath [ stdenv.cc.libc ]} \
      node_modules/.pnpm/@cloudflare+workerd-linux-*/node_modules/@cloudflare/workerd-linux-*/bin/workerd
    export SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
    # Test forks start background workers, so bound their concurrency as well.
    testWorkers=$((NIX_BUILD_CORES < 2 ? NIX_BUILD_CORES : 2))
    pnpm test --maxWorkers="$testWorkers"
    pnpm run test:integration --maxWorkers="$testWorkers"
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    # pnpm prune does not support this workspace with the packaged pnpm version.
    # Reinstall only the root and backend production dependencies from the offline store.
    rm -rf node_modules backend/node_modules frontend/node_modules docs/node_modules
    pnpm install --offline --ignore-scripts --frozen-lockfile --prod \
      --filter=aurral --filter=aurral-backend

    mkdir -p $out/lib/aurral/frontend
    cp -r package.json backend lib node_modules $out/lib/aurral/
    cp -r frontend/dist $out/lib/aurral/frontend/
    runHook postInstall
  '';

  postInstall = ''
    mkdir $out/bin
    cat > $out/bin/aurral <<EOL
    #!${runtimeShell} -e

    # Match upstream Dockerfile malloc settings.
    export LD_PRELOAD=${lib.getLib jemalloc}/lib/libjemalloc.so
    export MALLOC_CONF="\''${MALLOC_CONF:-narenas:2,background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0}"

    export LD_LIBRARY_PATH=${
      lib.makeLibraryPath [
        sqlite
      ]
    }
    export PATH=${
      lib.makeBinPath [
        nodejs_26
        ffmpeg
        yt-dlp
        cloudflared
      ]
    }\''${PATH:+:}\$PATH
    export FONTCONFIG_FILE=${finalAttrs.env.FONTCONFIG_FILE}
    export APP_VERSION=${finalAttrs.version}
    export NODE_ENV=production
    case "\$1" in
        resetAdminPassword)
        exec node $out/lib/aurral/backend/scripts/resetAdminPassword.ts "\$@"
        ;;
        server|"")
        exec node --max-semi-space-size=4 --optimize-for-size $out/lib/aurral/backend/dist/server.mjs
        ;;
        -h|--help|*)
        echo "Usage: (server|resetAdminPassword)"
        echo
        echo "We recommend using it in the service namespace. Example:"
        echo "sudo nsenter -t \\\$(systemctl show --property MainPID --value aurral.service) -a -e -S follow -G follow aurral resetAdminPassword -g"
        ;;
    esac
    EOL
    chmod +x $out/bin/aurral
  '';

  passthru = {
    tests = nixosTests.aurral;
    updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };
  };

  meta = {
    description = "Self-hosted music discovery, library management, and streaming";
    mainProgram = "aurral";
    homepage = "https://aurral.org";
    changelog = "https://github.com/lklynet/aurral/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.intersectLists lib.platforms.linux (lib.platforms.x86_64 ++ lib.platforms.aarch64);
    maintainers = with lib.maintainers; [
      hougo
      staticdev
    ];
  };
})
