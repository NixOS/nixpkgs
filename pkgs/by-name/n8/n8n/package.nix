{
  stdenv,
  lib,
  nixosTests,
  fetchFromGitHub,
  fetchpatch,
  nodejs,
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
  python3,
  node-gyp,
  cctools,
  xcbuild,
  sqlite,
  dart-sass,
  makeWrapper,
  jq,
}:
let
  python = python3.withPackages (
    ps: with ps; [
      websockets
    ]
  );
  pnpm =
    if stdenv.hostPlatform.isDarwin then
      # TODO: remove once pnpm_12 includes https://github.com/pnpm/pnpm/pull/17757
      pnpm_12.overrideAttrs (old: {
        patches = old.patches ++ [
          (fetchpatch {
            name = "fix-bin-shims-in-darwin-sandbox.patch";
            url = "https://github.com/pnpm/pnpm/commit/eb9efbdf93e284df2783efc8249f4fffe6c68664.patch?full_index=1";
            includes = [ "pnpm/crates/cmd-shim/src/shim/sh.rs" ];
            hash = "sha256-chQNGtWALr9A/UKdScoJD5REgb95/2Bs5x1FgkdQtP8=";
          })
        ];
      })
    else
      pnpm_12;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "n8n";
  version = "2.50.20";

  src = fetchFromGitHub {
    owner = "n8n-io";
    repo = "n8n";
    tag = "n8n@${finalAttrs.version}";
    hash = "sha256-6bxXZcvg17hi4WWIlIm0iI/rvHz0kkxx4SfuXKcVn8A=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-gGRgGwYWcrKzbmXaXxbnr0O6U4+hSBDfstDqOHa5EgQ=";
  };

  nativeBuildInputs = [
    pnpmConfigHook
    pnpm
    python3 # required to build sqlite3 bindings
    node-gyp # required to build sqlite3 bindings
    makeWrapper
    dart-sass
    jq
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
    xcbuild
  ];

  buildInputs = [
    nodejs
    sqlite
  ];

  buildPhase = ''
    runHook preBuild

    # Force sass-embedded npm package to use our dart-sass instead of bundled binaries
    substituteInPlace packages/frontend/editor-ui/node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'

    pushd packages/cli/node_modules/sqlite3
    npm_config_sqlite=${lib.getDev sqlite} node-gyp rebuild
    popd

    pnpm build --filter=n8n

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # mirrors upstream scripts/build-n8n.mjs
    # --no-optional avoids ERR_PNPM_DEPLOY_AMBIGUOUS_PEER
    pnpm --filter=n8n \
      --offline \
      --ignore-scripts \
      --prod \
      --config.inject-workspace-packages=true \
      deploy --no-optional $out/lib/n8n

    # dropped by --no-optional, needed by the Edit Image node
    mkdir -p $out/lib/n8n/node_modules/@napi-rs
    cp -r node_modules/.pnpm/@napi-rs+{canvas,image}-*/node_modules/@napi-rs/* $out/lib/n8n/node_modules/@napi-rs/

    pushd $out/lib/n8n
    rm -f pnpm-workspace.yaml pnpm-lock.yaml node_modules/.pnpm-workspace-state-v1.json node_modules/.modules.yaml

    # first-party *.map and node-definitions/**/*.ts are read at runtime
    find node_modules/.pnpm -name "*.map" -not -path "*@file+*packages+*" -delete
    find -type f \( -name "*.d.ts" -o -name "*.d.ts.map" -o -name "*.d.[mc]ts" \) -delete
    # deterministic key order
    jq -S . package.json > package.json.sorted
    mv package.json.sorted package.json

    popd

    # deploy copies sqlite3 from the store, without the bindings built above
    mkdir -p $out/lib/n8n/node_modules/sqlite3/build/Release
    cp packages/cli/node_modules/sqlite3/build/Release/node_sqlite3.node \
      $out/lib/n8n/node_modules/sqlite3/build/Release/

    mkdir -p $out/bin
    # node must be on PATH: in internal runner mode the CLI spawns the
    # JS task runner via `spawn('node', ...)`, and since 2.33 a failed
    # spawn crashes n8n instead of being silently ignored
    makeWrapper $out/lib/n8n/bin/n8n $out/bin/n8n \
      --set N8N_RELEASE_TYPE "stable" \
      --prefix PATH : ${lib.makeBinPath [ nodejs ]}

    # JavaScript runner
    makeWrapper ${nodejs}/bin/node $out/bin/n8n-task-runner \
      --add-flags "$out/lib/n8n/node_modules/@n8n/task-runner/dist/start.js"

    # Python runner
    mkdir -p $out/lib/n8n-task-runner-python
    cp -r packages/@n8n/task-runner-python/* $out/lib/n8n-task-runner-python/
    makeWrapper ${python}/bin/python $out/bin/n8n-task-runner-python \
      --add-flags "$out/lib/n8n-task-runner-python/src/main.py" \
      --prefix PYTHONPATH : "$out/lib/n8n-task-runner-python"

    runHook postInstall
  '';

  passthru = {
    tests = nixosTests.n8n;
    updateScript = ./update.sh;
  };

  # this package has ~80000 files, these take too long and seem to be unnecessary
  dontStrip = true;
  dontPatchELF = true;
  dontRewriteSymlinks = true;

  meta = {
    description = "Free and source-available fair-code licensed workflow automation tool";
    longDescription = ''
      Free and source-available fair-code licensed workflow automation tool.
      Easily automate tasks across different services.
    '';
    homepage = "https://n8n.io";
    changelog = "https://github.com/n8n-io/n8n/releases/tag/n8n@${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      gepbird
      AdrienLemaire
      sweenu
      wrbbz
    ];
    license = lib.licenses.sustainableUse;
    mainProgram = "n8n";
    platforms = lib.platforms.unix;
  };
})
