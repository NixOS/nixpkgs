{
  lib,
  stdenv,
  fetchFromGitHub,
  nodejs_22,
  yarn-berry_4,
  python3,
  gcc,
  gnumake,
  pkg-config,
  ghostscript,
  vips,
  chromium,
  unzip,
  makeWrapper,
  node-gyp,
  nix-update-script,
}:

let
  # Upstream pins yarn 4.13, which writes lockfile version 8. nixpkgs'
  # yarn-berry_4 is 4.14.1 and its offline hook (berry-4-offline.patch)
  # *throws* instead of migrating a lockfile in the sandbox, so a v8
  # lockfile cannot be installed at all. This is that same lockfile,
  # migrated once with `yarn install` against yarn 4.14 and vendored
  # next to this file, so the build consumes lockfile version 10 and
  # never needs to rewrite it.
  srcWithLock = stdenv.mkDerivation {
    name = "pagedjs-microservice-src";
    src = fetchFromGitHub {
      owner = "Coko-Foundation";
      repo = "pagedjs-microservice";
      rev = "8452b69bcf52a15d25aa8d8f4fa9e1cf1ee4f5c7";
      hash = "sha256-goNrJu4mCx3YxSUQSYzhG7PHZ0+ue070VA4sczIHcv8=";
    };
    dontBuild = true;
    installPhase = ''
      cp --recursive --no-preserve=mode $src/. $out
      cp ${./pagedjs-microservice.yarn.lock} $out/yarn.lock
    '';
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "pagedjs-microservice";
  version = "1.6.10";

  strictDeps = true;
  __structuredAttrs = true;

  src = srcWithLock;

  # Yarn Berry offline cache, produced from the vendored v10 lockfile.
  offlineCache = yarn-berry_4.fetchYarnBerryDeps {
    inherit (finalAttrs) src;
    hash = "sha256-cB9+kowIpP4pMQ/y9GFntlyRayyKib5hTuc+mADaFWY=";
  };

  nativeBuildInputs = [
    nodejs_22
    yarn-berry_4
    yarn-berry_4.yarnBerryConfigHook
    python3
    gnumake
    gcc
    pkg-config
    makeWrapper
    node-gyp
  ];

  # sharp builds against the system libvips instead of downloading a prebuilt one
  buildInputs = [
    ghostscript
    vips
  ];

  env = {
    # The service uses the system Chromium, not the one Puppeteer would download
    PUPPETEER_SKIP_DOWNLOAD = "true";
    PUPPETEER_SKIP_CHROMIUM_DOWNLOAD = "true";
    npm_config_nodedir = nodejs_22;
    # ghostscript4js looks for libgs below GS4JS_HOME
    GS4JS_HOME = "${ghostscript}/lib";
  };

  # The yarn hook installs with the project's lockfile
  # but does not build the native addons (@coko/server pulls in bcrypt;
  # the service itself needs ghostscript4js), so build them here.
  buildPhase = ''
    runHook preBuild

    substituteInPlace node_modules/bcrypt/binding.gyp \
      --replace-quiet "<(module_name)" "bcrypt_lib" \
      --replace-quiet "<(module_path)" "lib/binding/napi-v3"

    for module in bcrypt ghostscript4js; do
      (
        cd "node_modules/$module"
        ${nodejs_22}/bin/node ${node-gyp}/lib/node_modules/node-gyp/bin/node-gyp.js \
          rebuild --nodedir=${nodejs_22}
      )
    done

    # sharp: build against the system libvips instead of fetching a prebuilt one
    (
      cd node_modules/sharp
      SHARP_FORCE_GLOBAL_LIBVIPS=1 \
        ${nodejs_22}/bin/node ${node-gyp}/lib/node_modules/node-gyp/bin/node-gyp.js \
        rebuild --nodedir=${nodejs_22}
    )

    runHook postBuild
  '';

  installPhase = lib.concatStringsSep "\n" [
    "runHook preInstall"

    # The service resolves `temp/` and `static/` relative to its own directory,
    # which is read-only in the store; use the working directory instead (the
    # service runs from its state dir).
    ''
      for f in server/api/helpers.js server/api/pagedjs.controller.js server/services/cleanup.cron.js; do
        substituteInPlace $f \
          --replace-quiet "path.join(__dirname, '..', '..')" "process.cwd()" \
          --replace-quiet "path.join(__dirname, '..', 'static'" "path.join(process.cwd(), 'static'"
      done
    ''

    # pagedjs-cli launches puppeteer-core with neither an executable path (it
    # looks for a browser in ~/.cache/puppeteer) nor --no-sandbox (which the VM
    # needs, it has no user namespaces).
    ''
      substituteInPlace node_modules/pagedjs-cli/src/printer.js \
        --replace-quiet '"--disable-dev-shm-usage", "--export-tagged-pdf"]' \
        '"--disable-dev-shm-usage", "--export-tagged-pdf", "--no-sandbox"], executablePath: process.env.PUPPETEER_EXECUTABLE_PATH'
    ''

    # The service shells out to the CLI at the path of the upstream Docker image
    # and looks for the pre-rendered preview under `server/static`, while it
    # writes it to `static` (relative to the working directory).
    ''
      substituteInPlace server/api/pagedjs.controller.js \
        --replace-quiet "/home/node/pagedjs/node_modules/.bin/pagedjs-cli" \
        "node_modules/.bin/pagedjs-cli"
      substituteInPlace server/api/pagedjs.controller.js \
        --replace-quiet 'findHTMLFile(`server/static/''${id}`)' \
        'findHTMLFile(`static/''${id}`)'
    ''

    ''
      mkdir -p $out/lib/pagedjs $out/bin
      cp --recursive . $out/lib/pagedjs

      makeWrapper ${nodejs_22}/bin/node $out/bin/pagedjs-microservice \
        --add-flags "$out/lib/pagedjs/node_modules/.bin/coko-server" \
        --add-flags "start" \
        --set PUPPETEER_EXECUTABLE_PATH ${chromium}/bin/chromium \
        --set GS4JS_HOME ${ghostscript}/lib \
        --prefix PATH : ${
          lib.makeBinPath [
            ghostscript
            unzip
            chromium
          ]
        }
    ''

    "runHook postInstall"
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    homepage = "https://github.com/Coko-Foundation/pagedjs-microservice";
    description = "Paged.js microservice: renders HTML into paginated PDF for Coko apps";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    platforms = lib.platforms.all;
    mainProgram = "pagedjs-microservice";
  };
})
