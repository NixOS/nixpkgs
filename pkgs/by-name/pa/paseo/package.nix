{
  autoPatchelfHook,
  buildNpmPackage,
  callPackage,
  fetchFromGitHub,
  lib,
  libuv,
  makeWrapper,
  nix-update-script,
  nodejs_26,
  python3,
  stdenv,
}:

buildNpmPackage (finalAttrs: {
  pname = "paseo";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.20.3";
=======
<<<<<<< HEAD
  version = "0.20.3";
=======
  version = "0.21.5";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.21.5";
=======
  version = "0.20.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "getpaseo";
    repo = "paseo";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-4DkUx2/CtXIFj1meyvE6OOHlTHArQSOBmSFc9LkL4Lo=";
=======
<<<<<<< HEAD
    hash = "sha256-4DkUx2/CtXIFj1meyvE6OOHlTHArQSOBmSFc9LkL4Lo=";
=======
    hash = "sha256-O6hag4+NOuojLfLJRrsfEHB1w5drHLS7buCqeFNIKS0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-O6hag4+NOuojLfLJRrsfEHB1w5drHLS7buCqeFNIKS0=";
=======
    hash = "sha256-4DkUx2/CtXIFj1meyvE6OOHlTHArQSOBmSFc9LkL4Lo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nodejs = nodejs_26;

  npmDepsFetcherVersion = 2;
<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-VYcDowURgEphAw+/eUW5dZvo+rWb8oR+cCdSLa4dPgQ=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-VYcDowURgEphAw+/eUW5dZvo+rWb8oR+cCdSLa4dPgQ=";
=======
  npmDepsHash = "sha256-snh+Jb/hkyJs1s4T/QYcYvR8HoQQl9UGq/97jbAzpNQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-snh+Jb/hkyJs1s4T/QYcYvR8HoQQl9UGq/97jbAzpNQ=";
=======
  npmDepsHash = "sha256-VYcDowURgEphAw+/eUW5dZvo+rWb8oR+cCdSLa4dPgQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  npmRebuildFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    python3
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    libuv
    stdenv.cc.cc.lib
  ];

  dontNpmBuild = true;

  buildPhase = ''
    runHook preBuild

    npm run postinstall

    npm_config_build_from_source=true npm_config_nodedir=${finalAttrs.nodejs} \
      npm rebuild node-pty --workspace @getpaseo/server

    npm run build:server
    npm run build:daemon-web-ui

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # Compute the daemon's runtime closure by static module-graph tracing
    mkdir -p $out/lib/paseo
    node scripts/trace-daemon.mjs > daemon-files.txt

    while IFS= read -r path; do
      [ -z "$path" ] && continue
      mkdir -p "$out/lib/paseo/$(dirname "$path")"
      cp -a "$path" "$out/lib/paseo/$path"
    done < daemon-files.txt

    # The CLI resolves this export to locate the supervisor without loading it.
    cp packages/server/dist/server/server/exports.js \
      $out/lib/paseo/packages/server/dist/server/server/

    nodePty=packages/server/node_modules/node-pty
    mkdir -p "$out/lib/paseo/$nodePty/build"
    cp -a "$nodePty/build/Release" "$out/lib/paseo/$nodePty/build/"

    # Root package.json lets node resolve the workspace layout when the
    # CLI/server bin starts from $out.
    cp package.json $out/lib/paseo/

    cp -r packages/server/dist/server/web-ui $out/lib/paseo/packages/server/dist/server/

    mkdir -p $out/bin

    makeWrapper ${finalAttrs.nodejs}/bin/node $out/bin/paseo-server \
      --add-flags "$out/lib/paseo/packages/server/dist/scripts/supervisor-entrypoint.js" \
      --set PASEO_NODE_ENV production

    makeWrapper ${finalAttrs.nodejs}/bin/node $out/bin/paseo \
      --add-flags "$out/lib/paseo/packages/cli/dist/index.js" \
      --set NODE_PATH "$out/lib/paseo/node_modules"

    runHook postInstall
  '';

  passthru = {
    desktop = callPackage ./desktop.nix {
      inherit (finalAttrs)
        meta
        nodejs
        npmDeps
        npmDepsFetcherVersion
        src
        version
        ;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Orchestrate multiple coding agents from desktop and mobile";
    homepage = "https://github.com/getpaseo/paseo";
    changelog = "https://github.com/getpaseo/paseo/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ adamcstephens ];
    mainProgram = "paseo";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
