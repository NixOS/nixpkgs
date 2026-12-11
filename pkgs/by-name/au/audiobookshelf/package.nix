{
  lib,
  fetchFromGitHub,
  buildNpmPackage,
  buildPackages,
  callPackage,
  nodejs_24,
  nodejs-slim_24,
  ffmpeg_9-headless,
  nunicode,
  sqlite,
  typescript_5,
  jq,
  nixosTests,
  nix-update-script,
  routerBasePath ? "/audiobookshelf",
}:

buildNpmPackage (finalAttrs: {
  pname = "audiobookshelf";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.38.0";
=======
<<<<<<< HEAD
  version = "2.38.0";
=======
  version = "2.39.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.39.0";
=======
  version = "2.38.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "advplyr";
    repo = "audiobookshelf";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-A7kJ2P0v/CplAZVt1O9BdEWLiZOTf8RKTrD7vMMSOaM=";
  };

  npmDepsHash = "sha256-wM/l/CUcf7ajyHG623VpJlte68I/6Vhwbr4L90K+ORM=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-PWKUSexL/SkPNxjXOaGNC2cYFQtKuCfG2ArwczHqim4=";
  };

  npmDepsHash = "sha256-llnLOD3FUIduE27J0pND3jIimwNI0oHfxOK06EaWYCc=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-A7kJ2P0v/CplAZVt1O9BdEWLiZOTf8RKTrD7vMMSOaM=";
  };

  npmDepsHash = "sha256-wM/l/CUcf7ajyHG623VpJlte68I/6Vhwbr4L90K+ORM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nodejs = nodejs_24;

  nativeBuildInputs = [
    typescript_5
    jq
  ];

  buildInputs = [
    nodejs-slim_24
    sqlite
  ];

  inherit (buildPackages.npmHooks.override { nodejs = nodejs-slim_24; }) npmInstallHook;

  npmInstallFlags = [
    "--omit=dev"
    "--omit=optional"
  ];
  npmRebuildFlags = [ "--sqlite=${lib.getDev sqlite}" ];
  npmBuildScript = "build:server";

  makeWrapperArgs = [
    "--set"
    "FFMPEG_PATH"
    (lib.getExe ffmpeg_9-headless)
    "--set"
    "FFPROBE_PATH"
    (lib.getExe' ffmpeg_9-headless "ffprobe")
    "--set"
    "NODE_ENV"
    "production"
    "--set"
    "NUSQLITE3_PATH"
    "${nunicode.sqlite}/lib/libnusqlite3"
    "--set"
    "ROUTER_BASE_PATH"
    (lib.escapeShellArg routerBasePath)
    "--set"
    "SKIP_BINARIES_CHECK"
    "1"
    "--set"
    "SOURCE"
    "nixpkgs"
  ];

  preInstall = ''
    rm -r \
      node_modules/{.bin,@types} \
      node_modules/sqlite3/{binding.gyp,deps,src} \
      node_modules/sqlite3/build/{Makefile,binding.Makefile,config.gypi,node_sqlite3.target.mk} \
      node_modules/sqlite3/build/Release/{.deps,obj.target}

    shopt -s globstar
    rm node_modules/**/*.{map,ts,mts,cts}
    shopt -u globstar

    patchShebangs --host --update node_modules
  '';

  installPhase = ''
    runHook preInstall

    packageOut="$out/lib/node_modules/$(jq --raw-output '.name' package.json)"

    mkdir -p "$packageOut"/{client,dist-server}
    cp -r dist-server/{index.js,package.json,server} "$packageOut"/dist-server/
    cp -r node_modules package.json "$packageOut"/
    cp -r ${finalAttrs.passthru.client} "$packageOut"/client/dist

    nodejsInstallExecutables

    runHook postInstall
  '';

  disallowedReferences = [ finalAttrs.nodejs ];

  passthru = {
    client = callPackage ./client.nix {
      inherit (finalAttrs) src version nodejs;
      inherit routerBasePath;
    };
    tests.basic = nixosTests.audiobookshelf;
    updateScript = nix-update-script { extraArgs = [ "--subpackage=client" ]; };
  };

  meta = {
    homepage = "https://www.audiobookshelf.org/";
    description = "Self-hosted audiobook and podcast server";
    changelog = "https://github.com/advplyr/audiobookshelf/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      jvanbruegge
      adamcstephens
      tebriel
      connor-grady
    ];
    platforms = lib.platforms.linux;
    mainProgram = "audiobookshelf";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
  };
})
