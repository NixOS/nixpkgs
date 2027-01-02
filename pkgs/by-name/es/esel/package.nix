{
  lib,
  stdenv,
  fetchPnpmDeps,
  fetchurl,
  nodejs_26,
  nodejs-slim_26,
  node-gyp,
  pkg-config,
  python3,
  pnpm_11,
  pnpmConfigHook,
  makeWrapper,
  vips,
  nixosTests,
}:

let
  nodejs = nodejs_26;
  pnpm = pnpm_11.override { nodejs-slim = nodejs-slim_26; };

  # The upstream repository is currently private, so the source is taken from
  # the local checkout instead of fetchFromGitHub.
  srcRoot = /home/onny/projects/esel-next;

  # sharp's build script requires node-addon-api, which is not declared as a
  # dependency by sharp itself.
  node-addon-api = fetchurl {
    url = "https://registry.npmjs.org/node-addon-api/-/node-addon-api-7.1.1.tgz";
    hash = "sha256-sQRV0VqXfAzRehyw62eeA9k5+O+NQwLrM+H3jazHH4I=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "esel";
  version = "0-unstable-2026-12-29";

  src = lib.fileset.toSource {
    root = srcRoot;
    fileset = lib.fileset.unions [
      (srcRoot + "/package.json")
      (srcRoot + "/pnpm-lock.yaml")
      (srcRoot + "/pnpm-workspace.yaml")
      (srcRoot + "/packages/backend")
      (srcRoot + "/packages/db")
    ];
  };

  pnpmWorkspaces = [ "esel-backend..." ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-iIenKFPbCPbrpBctydkCykZJsVM/UUGReMmR/qdSMYQ=";
  };

  nativeBuildInputs = [
    nodejs
    node-gyp
    pkg-config
    python3
    pnpm
    pnpmConfigHook
    makeWrapper
  ];

  buildInputs = [ vips ];

  env = {
    NODE_ENV = "production";
    SHARP_FORCE_GLOBAL_LIBVIPS = "1";
    npm_config_nodedir = nodejs;
  };

  buildPhase = ''
    runHook preBuild

    # Build sharp against the system libvips instead of using its prebuilt
    # binaries.
    rm -rf node_modules/.pnpm/@img+sharp-*
    sharpDir=$(readlink -f packages/backend/node_modules/sharp)
    mkdir -p "$TMPDIR/node-addon-api"
    tar xf ${node-addon-api} -C "$TMPDIR/node-addon-api" --strip-components=1
    ln -sfn "$TMPDIR/node-addon-api" "$(dirname "$sharpDir")/node-addon-api"
    export NODE_PATH="${node-gyp}/lib/node_modules''${NODE_PATH:+:$NODE_PATH}"
    (cd "$sharpDir" && node install/build.js)

    pnpm --filter=esel-backend build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/esel $out/bin
    pnpm --filter=esel-backend deploy --prod --offline $out/lib/esel

    # pnpm deploy installs the prebuilt sharp binaries from the store; replace
    # them with the sharp addon compiled against the system libvips.
    sharpDir=$(readlink -f packages/backend/node_modules/sharp)
    deployedSharp=$(readlink -f "$out/lib/esel/node_modules/sharp")
    mkdir -p "$deployedSharp/src/build/Release"
    cp "$sharpDir/src/build/Release/"*.node "$deployedSharp/src/build/Release/"
    rm -rf "$out/lib/esel/node_modules/.pnpm"/@img+sharp-*
    find "$out/lib/esel/node_modules" -path '*/@img/sharp-*' -delete

    cp -r packages/backend/build $out/lib/esel/build
    cp packages/db/migrate.js $out/lib/esel/
    cp -r packages/db/drizzle $out/lib/esel/

    makeWrapper ${lib.getExe nodejs} $out/bin/esel \
      --set NODE_ENV production \
      --set SHARP_FORCE_GLOBAL_LIBVIPS 1 \
      --add-flags "$out/lib/esel/node_modules/@remix-run/serve/dist/cli.js" \
      --add-flags "$out/lib/esel/build/server/index.js"

    makeWrapper ${lib.getExe nodejs} $out/bin/esel-migrate \
      --add-flags "$out/lib/esel/migrate.js"

    runHook postInstall
  '';

  passthru = {
    tests.nixos = nixosTests.esel;
  };

  meta = {
    description = "Bike-rental platform for esel.ac";
    homepage = "https://esel.ac";
    license = lib.licenses.mit;
    mainProgram = "esel";
    maintainers = with lib.maintainers; [ onny ];
    platforms = lib.platforms.linux;
  };
})
