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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.2.0";
=======
<<<<<<< HEAD
  version = "3.2.0";
=======
  version = "3.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.4.0";
=======
  version = "3.2.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "lklynet";
    repo = "aurral";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-F8Ua3NhkTB/4wkDq56R9nvGYRG4nKlldDfor9Gxf43w=";
  };

  postPatch = relaxNodeVersion;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    postPatch = relaxNodeVersion;
    fetcherVersion = 5;
    hash = "sha256-4x70UJyASgVsSnN354ACRIuNCh2+4yyU8HqJ22YDI7w=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-BCPdf6MSHiJ/GS5tbItatyul8BhM+1dr8b7kvJfIR4A=";
  };

  postPatch = relaxNodeVersion + ''
    # One generated slskd test executable still uses an impure shebang.
    substituteInPlace .tests/download/managed-slskd.test.ts \
      --replace-fail '#!/usr/bin/env node' '#!${lib.getExe nodejs_26}'
  '';

  # The server does not need Electron or the desktop installers.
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
    hash = "sha256-ZDtYGIRX2VULi1zzVmgM1/TVpKi/v4UcUMSvjgs/oYE=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-F8Ua3NhkTB/4wkDq56R9nvGYRG4nKlldDfor9Gxf43w=";
  };

  postPatch = relaxNodeVersion;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    postPatch = relaxNodeVersion;
    fetcherVersion = 5;
    hash = "sha256-4x70UJyASgVsSnN354ACRIuNCh2+4yyU8HqJ22YDI7w=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs_26
    pnpm
    pnpmConfigHook
  ];

  buildPhase = ''
    runHook preBuild
<<<<<<< HEAD
<<<<<<< HEAD
    pnpm rebuild
    pnpm --filter aurral-frontend run build
=======
<<<<<<< HEAD
    pnpm rebuild
    pnpm --filter aurral-frontend run build
=======
    pnpm --filter='!aurral-desktop' rebuild
    pnpm --filter aurral-frontend run build
    pnpm run build:backend
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    pnpm --filter='!aurral-desktop' rebuild
    pnpm --filter aurral-frontend run build
    pnpm run build:backend
=======
    pnpm rebuild
    pnpm --filter aurral-frontend run build
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    runHook postBuild
  '';

  env.VITE_APP_VERSION = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  env.pnpm_config_verify_deps_before_run = "false";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  env.pnpm_config_verify_deps_before_run = "false";
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
    export LD_PRELOAD=${lib.getLib jemalloc}/lib/libjemalloc.so
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    export MALLOC_CONF="\''${MALLOC_CONF:-narenas:2,background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0}"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    export MALLOC_CONF="\''${MALLOC_CONF:-narenas:2,background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0}"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
        exec node --max-semi-space-size=4 $out/lib/aurral/backend/server.ts
=======
<<<<<<< HEAD
        exec node --max-semi-space-size=4 $out/lib/aurral/backend/server.ts
=======
        exec node --max-semi-space-size=4 --optimize-for-size $out/lib/aurral/backend/dist/server.mjs
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        exec node --max-semi-space-size=4 --optimize-for-size $out/lib/aurral/backend/dist/server.mjs
=======
        exec node --max-semi-space-size=4 $out/lib/aurral/backend/server.ts
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
    updateScript = nix-update-script { };
=======
<<<<<<< HEAD
    updateScript = nix-update-script { };
=======
    updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };
=======
    updateScript = nix-update-script { };
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
