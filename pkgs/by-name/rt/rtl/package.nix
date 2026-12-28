{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  jq,
  makeWrapper,
  nix-update-script,
  nodejs_24,
  nodejs-slim_24,
  npm-lockfile-fix,
}:

buildNpmPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "rtl";
  version = "0.15.19";

  src = fetchFromGitHub {
    owner = "Ride-The-Lightning";
    repo = "RTL";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9XooMaRwl4jrdpZxG6Cba6u0qUmatZcAn8q/WUB8sVg=";

    # Upstream's lockfile omits resolved URLs and integrity hashes for most dependencies.
    postFetch = ''
      ${lib.getExe npm-lockfile-fix} $out/package-lock.json
    '';
  };

  # Match upstream's Docker image and its supported Node.js versions.
  nodejs = nodejs_24;

  # npm requests registry metadata for some locked packages because of conflicting overrides
  # (https://github.com/npm/cli/issues/9996). Version 2 also caches that metadata.
  # Remove once a release includes https://github.com/Ride-The-Lightning/RTL/pull/1891.
  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-rcjF/Ch99YVR+sKGeqx/QCCV+uqgKKORxzAWkdqjB6Y=";
  # Some dependencies require Angular 21, while upstream still uses Angular 20.
  npmFlags = [ "--legacy-peer-deps" ];
  npmBuildScript = "buildfrontend";

  nativeBuildInputs = [
    jq
    makeWrapper
  ];

  buildInputs = [ nodejs-slim_24 ];

  env.CI = true;

  postPatch = ''
    # Default to storing the database with the configuration, outside the Nix store.
    substituteInPlace server/utils/config.ts \
      --replace-fail "join(dirname(fileURLToPath(import.meta.url)), '..', '..')" \
        "config.rtlConfFilePath"

    # These tests expect the backup files to be written within 1 s or 100 ms. Slow or busy
    # builders need longer, e.g. aarch64-linux: https://hydra.nixos.org/build/352530216
    # Remove once a release includes https://github.com/Ride-The-Lightning/RTL/pull/1892.
    substituteInPlace test/backend/lnd-getinfo-backup.test.mjs \
      --replace-fail "setTimeout(resolve, 1000)" "setTimeout(resolve, 10000)" \
      --replace-fail "setTimeout(resolve, 100))" "setTimeout(resolve, 10000))"
  '';

  preBuild = ''
    # Build both components from source instead of using the committed bundles.
    rm -r frontend backend
  '';

  postBuild = ''
    npm run buildbackend
  '';

  doCheck = true;
  # The backend tests start local HTTP servers.
  __darwinAllowLocalNetworking = true;
  checkPhase = ''
    runHook preCheck

    npm run testbackend

    runHook postCheck
  '';

  preInstall = ''
    jq '.files = ["rtl.js", "frontend", "backend"]' package.json > package.json.tmp
    mv package.json.tmp package.json
  '';

  postInstall = ''
    # Replace the build-time Node.js shebangs with the slim runtime.
    patchShebangs --host --update "$out/lib/node_modules/rtl/node_modules"

    # Keep the default configuration directory outside the Nix store.
    makeWrapper ${lib.getExe nodejs-slim_24} $out/bin/rtl \
      --set-default RTL_CONFIG_PATH . \
      --add-flags "$out/lib/node_modules/rtl/rtl.js"

    install -Dm644 Sample-RTL-Config.json $out/share/doc/rtl/Sample-RTL-Config.json
  '';

  outputChecks.out.disallowedRequisites = [
    nodejs_24
    nodejs-slim_24.npm
    nodejs-slim_24.corepack
    nodejs-slim_24.python
    finalAttrs.npmDeps
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Web interface for LND, Core Lightning and Eclair";
    homepage = "https://github.com/Ride-The-Lightning/RTL";
    changelog = "https://github.com/Ride-The-Lightning/RTL/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ prusnak ];
    mainProgram = "rtl";
  };
})
