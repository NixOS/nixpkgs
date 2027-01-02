{
  autoPatchelfHook,
  buildNpmPackage,
  callPackage,
  fetchFromGitHub,
  lib,
  libuv,
  makeWrapper,
  nix-update-script,
  nixosTests,
  nodejs_26,
  python3,
  stdenv,
}:

buildNpmPackage (finalAttrs: {
  pname = "paseo";
  version = "0.23.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "getpaseo";
    repo = "paseo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zWVibxqoNFmB2qrE+LRzcb/JHlO5qkfyBDjbjTF4AQw=";
  };

  nodejs = nodejs_26;

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-PpmmLe2yIOEi50VavueDGnPzsPeJVquwjs4N9UT2KwE=";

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

    # Bypass npm's install-script policy and prevent fallback to a bundled binary.
    (
      nodePty=$(node -p 'require("node:path").dirname(require.resolve("node-pty/package.json", { paths: ["./packages/server"] }))')
      cd "$nodePty"
      rm -rf prebuilds
      node "$npm_config_node_gyp" rebuild
      node scripts/post-install.js
    )

    npm run build:server
    npm run build:daemon-web-ui

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # The trace also includes node-pty's selected native addon and helper files.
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
    tests.nixos = nixosTests.paseo;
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
