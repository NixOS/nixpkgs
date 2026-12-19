{
  lib,
  stdenv,
  bun,
  fetchFromGitHub,
  makeBinaryWrapper,
  nix-update-script,
  nodejs,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  zstd,
}:

let
  # Same fetcher as pkgs/by-name/op/opencode (#589032): bun's package cache for every platform
  # in bun.lock, normalized into a reproducible tarball; the build installs offline from it.
  # Only difference: dontInstall/dontFixup, since agentcore-cli's source has a Makefile without
  # an install target.
  fetchBunDeps =
    {
      pname,
      src,
      version,
      hash ? lib.fakeHash,
    }:
    stdenv.mkDerivation {
      pname = "${pname}-bun-deps";
      inherit version src;

      __structuredAttrs = true;
      strictDeps = true;

      impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [
        "GIT_PROXY_COMMAND"
        "SOCKS_SERVER"
      ];

      nativeBuildInputs = [
        bun
        writableTmpDirAsHomeHook
        zstd
      ];

      dontConfigure = true;

      buildPhase = ''
        runHook preBuild

        export BUN_INSTALL_CACHE_DIR=$(mktemp -d)/bun-cache
        bun pm fetch --os='*' --cpu='*' --libc='*'
        find "$BUN_INSTALL_CACHE_DIR" -mindepth 2 -maxdepth 3 -type l -delete
        find "$BUN_INSTALL_CACHE_DIR" -mindepth 1 -maxdepth 2 -type d -empty -delete

        mkdir -p $out
        LC_ALL=C tar \
          --sort=name \
          --mtime="@$SOURCE_DATE_EPOCH" \
          --owner=0 --group=0 --numeric-owner \
          --pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime \
          --zstd -cf $out/bun-cache.tar.zst \
          -C "$BUN_INSTALL_CACHE_DIR" .

        runHook postBuild
      '';

      dontInstall = true;
      dontFixup = true;

      outputHash = hash;
      outputHashMode = "recursive";
    };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "agentcore-cli";
  version = "1.7.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "aws";
    repo = "agentcore-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AwlB3yHPMizmZPtIA3nPGzyW/DaOz0CjthDdJnwkXBU=";
  };

  bunDeps = fetchBunDeps {
    inherit (finalAttrs) pname version src;
    hash = "sha256-o5NZfitwDq2kStEBs+Pb1REH9e/9RJyu+LHRwbPm2F8=";
  };

  nativeBuildInputs = [
    bun
    makeBinaryWrapper
    writableTmpDirAsHomeHook
    zstd
  ];

  buildInputs = [ nodejs ];

  # The update notice suggests `agentcore update`, which runs `npm install --global`.
  postPatch = ''
    substituteInPlace src/index.ts \
      --replace-fail 'await printUpdateNotice(cliVersionManager, io.stderr);' ""
  '';

  configurePhase = ''
    runHook preConfigure

    export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
    tar --zstd --no-same-owner -xf "$bunDeps/bun-cache.tar.zst" -C "$BUN_INSTALL_CACHE_DIR"

    bun install --offline --frozen-lockfile --ignore-scripts --no-progress

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    bun scripts/build.ts bundle

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # dist/main.js leaves @aws-cdk/toolkit-lib, @aws-cdk/cloudformation-diff and
    # @napi-rs/keyring external, so ship the production dependencies alongside it,
    # as `npm install --global @aws/agentcore` would.
    rm -rf node_modules
    bun install --offline --frozen-lockfile --ignore-scripts --no-progress --production

    libdir=$out/lib/node_modules/@aws/agentcore
    mkdir -p $libdir
    cp -r dist node_modules package.json $libdir/

    # CDK projects are installed and synthesized with `npm`; prefer the user's own.
    makeWrapper ${lib.getExe nodejs} $out/bin/agentcore \
      --add-flags $libdir/dist/index.js \
      --suffix PATH : ${lib.makeBinPath [ nodejs ]}

    runHook postInstall
  '';

  # Only JavaScript and one prebuilt N-API module; nothing worth stripping.
  dontStrip = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  doInstallCheck = true;
  versionCheckKeepEnvironment = [ "HOME" ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--subpackage"
      "bunDeps"
    ];
  };

  meta = {
    description = "Command-line interface for creating, deploying and operating Amazon Bedrock AgentCore agents";
    homepage = "https://github.com/aws/agentcore-cli";
    changelog = "https://github.com/aws/agentcore-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ mikatammi ];
    mainProgram = "agentcore";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      # @napi-rs/keyring ships its N-API module prebuilt
      binaryNativeCode
    ];
    # Building needs bun on the build platform.
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
