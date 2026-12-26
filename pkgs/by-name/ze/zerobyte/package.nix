{
  lib,
  stdenv,
  bun,
  fetchFromGitHub,
  makeBinaryWrapper,
  nix-update-script,
  nodejs,
  rclone,
  restic,
  writableTmpDirAsHomeHook,
  nixosTests,
}:

let
  buildNodeModules =
    finalAttrs:
    stdenv.mkDerivation {
      pname = "${finalAttrs.pname}-node_modules";
      inherit (finalAttrs) version src;

      __structuredAttrs = true;
      strictDeps = true;

      impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [
        "GIT_PROXY_COMMAND"
        "SOCKS_SERVER"
      ];

      nativeBuildInputs = [
        bun
        writableTmpDirAsHomeHook
      ];

      dontConfigure = true;

      buildPhase = ''
        runHook preBuild

        bun install \
          --cpu="*" \
          --os="*" \
          --frozen-lockfile \
          --ignore-scripts \
          --no-progress
        bun --bun ${./canonicalize-node-modules.ts}
        bun --bun ${./normalize-bun-binaries.ts}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p $out
        cp -R ./node_modules $out/node_modules
        # The agent has workspace-local dependency links in Bun's isolated layout.
        cp -R --parents ./apps/agent/node_modules "$out"
        # Keep workspace packages so the workspace symlinks inside
        # node_modules keep resolving.
        cp -R ./packages $out/packages

        # Windows executables are never used on the supported platforms and
        # can be quarantined by endpoint security software.
        find $out -type f -name '*.exe' -delete

        runHook postInstall
      '';

      # Required, otherwise the fixed-output derivation references store paths.
      dontFixup = true;

      outputHash = "sha256-W5DEhmOw09xdtZR2BzRr2C1avRj6H1b68OMHlG81a4A=";
      outputHashAlgo = "sha256";
      outputHashMode = "recursive";
    };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zerobyte";
  version = "0.44.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "nicotsx";
    repo = "zerobyte";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2B1ZnYioKLpg6HWX+MnSmxX5wCeXaMCXhAUrBJi40v8=";
  };

  nativeBuildInputs = [
    bun
    makeBinaryWrapper
    nodejs
    writableTmpDirAsHomeHook
  ];

  # Displayed in the web interface.
  env = {
    VITE_APP_VERSION = finalAttrs.version;
    VITE_RESTIC_VERSION = restic.version;
    VITE_RCLONE_VERSION = rclone.version;
  };

  configurePhase = ''
    runHook preConfigure

    cp -R ${finalAttrs.passthru.node_modules}/node_modules ./node_modules
    cp -R ${finalAttrs.passthru.node_modules}/apps/agent/node_modules ./apps/agent/
    cp -R ${finalAttrs.passthru.node_modules}/packages/. ./packages/
    chmod -R u+w ./node_modules ./apps/agent/node_modules ./packages
    patchShebangs --build ./node_modules

    # Nitro embeds build and asset timestamps, and collects assets in parallel.
    # Use a stable timestamp and sort the completed asset map before serializing.
    substituteInPlace node_modules/nitro/dist/_build/common.mjs \
      --replace-fail 'new Date()).toJSON()' 'new Date(Number(process.env.SOURCE_DATE_EPOCH) * 1000)).toJSON()' \
      --replace-fail 'stat.mtime.toJSON()' 'new Date(Number(process.env.SOURCE_DATE_EPOCH) * 1000).toJSON()' \
      --replace-fail 'JSON.stringify(assets, null, 2)' 'JSON.stringify(Object.fromEntries(Object.keys(assets).sort().map((id) => [id, assets[id]])), null, 2)'

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    bun run build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/zerobyte
    cp -R .output $out/lib/zerobyte/.output
    cp package.json $out/lib/zerobyte/package.json
    # Database migrations, loaded by the server at startup.
    cp -R app/drizzle $out/lib/zerobyte/migrations

    makeBinaryWrapper ${lib.getExe bun} $out/bin/zerobyte \
      --chdir "$out/lib/zerobyte" \
      --prefix PATH : ${
        lib.makeBinPath [
          bun
          restic
          rclone
        ]
      } \
      --set NODE_ENV "production" \
      --set APP_VERSION "${finalAttrs.version}" \
      --set-default MIGRATIONS_PATH "$out/lib/zerobyte/migrations" \
      --add-flags "$out/lib/zerobyte/.output/server/index.mjs"

    install -Dm644 LICENSE $out/share/doc/zerobyte/LICENSE
    install -Dm644 NOTICES.md $out/share/doc/zerobyte/NOTICES.md
    cp -R LICENSES $out/share/doc/zerobyte/LICENSES

    runHook postInstall
  '';

  passthru = {
    node_modules = buildNodeModules finalAttrs;
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "node_modules"
      ];
    };
    tests = {
      inherit (nixosTests) zerobyte;
    };
  };

  meta = {
    description = "Backup automation for self-hosters, built on top of restic";
    homepage = "https://github.com/nicotsx/zerobyte";
    changelog = "https://github.com/nicotsx/zerobyte/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ pbek ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    mainProgram = "zerobyte";
  };
})
