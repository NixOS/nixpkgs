{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchYarnDeps,
  fetchzip,
  yarnConfigHook,
  yarnInstallHook,
  # Warning(compatibility): libtidy-updated 0.4.1 builds against nan 2.22,
  # which predates the removal of v8::FunctionCallbackInfo::Holder (V8 12.5).
  # Upstream runs node 18 and in nixpkgs only 22
  # still exposes the API that nan 2.22 targets.
  nodejs_22,
  makeWrapper,
  openjdk11,
  git,
  python3,
  gnumake,
  gcc,
  imagemagick,
  potrace,
  node-gyp,
  node-pre-gyp,
  nix-update-script,
  nixosTests,
}:

let
  # Wax seeds its page templates by cloning one repository per template from
  # `gitlab.coko.foundation`, which no longer resolves. The same repositories are
  # mirrored on GitHub; fetch them here and seed from the local copies, so a
  # first start needs no network access.
  templateSrc =
    name: rev: hash:
    fetchzip {
      url = "https://github.com/Coko-Foundation/ketty-template-${name}/archive/${rev}.tar.gz";
      inherit hash;
    };

  templates = {
    vanilla =
      templateSrc "vanilla" "d3c62686c2108e66dbd19e9e462f4ffaac4508e1"
        "sha256-CYv71Kwj6FwQWCFiaPiznbycHOxuFW2axb/mbAjCh44=";
    significa =
      templateSrc "significa" "9429b2d44790bfaa5164f7e3b468be10573fcb7b"
        "sha256-S6FPwSDKfwDq0n2T7JIKwUFnkgOtnOByt0R28fI/1iM=";
    bikini =
      templateSrc "bikini" "49bacdafd6b7134386f17d091af1e7f465fafd06"
        "sha256-iWaAJUh+gPI6ftwmD+lRFkjyBL8wsk3sWlsa66eyDC0=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "wax-server";
  version = "0-unstable-2025-10-07";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Wax-Platform";
    repo = "Wax";
    rev = "e87966c0b3c629e3ae03ba3423f8cb8c4ce8a6d7";
    hash = "sha256-2gOv6S9TfzAZH5OloNtRo1jJFvfrrP8/i2zNX6hEq2U=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/server";

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/packages/server/yarn.lock";
    hash = "sha256-k7yj54kvu6/goB+PK6uVLABPbf1W+eXwYCl82Yi1qlc=";
  };

  nativeBuildInputs = [
    yarnConfigHook
    yarnInstallHook
    nodejs_22
    makeWrapper
    openjdk11
    git
    python3
    gnumake
    gcc
    node-gyp
    node-pre-gyp
  ];

  buildInputs = [
    imagemagick
    potrace
  ];

  env = {
    JAVA_HOME = "${openjdk11}/lib/openjdk";
    # Building the native addons with node-gyp requires node headers
    # See https://nixos.org/manual/nixpkgs/unstable/#javascript-yarn2nix-pitfalls
    npm_config_nodedir = nodejs_22;
  };

  postInstall = lib.concatStringsSep "\n" [
    # `yarnInstallHook` installs with `--ignore-scripts`,
    # so the two addons that install through
    # `node-pre-gyp install --fallback-to-build`
    # (bcrypt and libtidy-updated) never get built.
    #
    # So build them with node-gyp directly:
    # their binding.gyp takes module_name/module_path from node-pre-gyp's command line,
    # thus substitute those in, and pass `--nodedir` explicitly
    # since libtidy's bundled nan (2.22) predates the V8 12.5 API change.
    ''
      cd $out/lib/node_modules/server
      substituteInPlace node_modules/bcrypt/binding.gyp \
        --replace-quiet "<(module_name)" "bcrypt_lib" \
        --replace-quiet "<(module_path)" "lib/binding/napi-v3"
      substituteInPlace node_modules/libtidy-updated/binding.gyp \
        --replace-quiet "<(module_name)" "tidy" \
        --replace-quiet "<(module_path)" "lib"
      for module in bcrypt libtidy-updated; do
        pushd "node_modules/$module"
        ${nodejs_22}/bin/node ${node-gyp}/lib/node_modules/node-gyp/bin/node-gyp.js \
          rebuild --nodedir=${nodejs_22}
        popd
      done
    ''
    # coko-server must be run with the same node the addons were compiled against;
    # using yarn instead of node would pick up whatever node yarn itself was built for.
    #
    # Also, the server resolves its components from the current working directory
    # and creates `$PWD/tmp`, so the caller must run it in a writable directory
    # that also exposes the package's `node_modules`.
    #
    # The template seeding task clones the page templates into
    # `<script dir>/../../templates`, i.e. inside this read-only store output.
    # Point it at the working directory instead, which is writable.
    ''
      substituteInPlace $out/lib/node_modules/server/scripts/seeds/templates.js \
        --replace-quiet "path.join(__dirname, '..', '..', 'templates'" \
        "path.join(process.cwd(), 'templates'"
    ''
    # `path.join(__dirname, '..', '..', 'templates', name)` is formatted
    # across several lines by prettier; the two dummy components inserted here
    # cancel the two following '..' entries, so the result is `$PWD/templates/<name>`.
    ''
      substituteInPlace $out/lib/node_modules/server/scripts/seeds/templates.js \
        --replace-quiet "__dirname," \
        "process.cwd(), 'a', 'b',"
      substituteInPlace $out/lib/node_modules/server/scripts/helpers/templates.js \
        --replace-quiet "path.join(__dirname, '..', '..', 'templates'" \
        "path.join(process.cwd(), 'templates'"
    ''
    # The templates are fetched by Nix, so they are plain directories,
    # not git repositories; copy them into place instead of cloning.
    ''
      substituteInPlace $out/lib/node_modules/server/scripts/helpers/templates.js \
        --replace-quiet "git clone " \
        "mkdir -p ./templates && cp --recursive --no-preserve=mode "
    ''
    # The seeding error handler calls `fs.remove(undefined)`
    # (the variable is only defined inside the `try`)
    # and then rethrows `new Error(e.message)`,
    # so the real cause is lost: all that reaches the journal is a TypeError
    # from the broken cleanup. Log the original error and rethrow it as-is,
    # which keeps its stack.
    ''
      substituteInPlace $out/lib/node_modules/server/scripts/seeds/templates.js \
        --replace-quiet "throw new Error(e.message)" \
        "console.error('failed to seed page templates:', e); throw e"
    ''
    # `fileStorage` from @coko/server has no `deleteFiles` in this version
    # (the deletion helper is a module-level export),
    # so the epub cleanup raised `TypeError: fileStorage.deleteFiles is not a function`
    # inside a promise chain and took the process down whenever an EPUB export failed.
    ''
      substituteInPlace $out/lib/node_modules/server/controllers/microServices.controller.js \
        --replace-quiet "await fileStorage.deleteFiles([storedObjects[0].key])" \
        "try { if (typeof fileStorage.deleteFiles === 'function') await fileStorage.deleteFiles([storedObjects[0].key]) } catch (e) { logger.warn('epub cleanup failed:', e.message) }"
    ''
    # `shutdownFn` in @coko/server does `await server.close()` without checking
    # the module-level `server`, so stopping the unit dies with
    # `TypeError: Cannot read properties of undefined (reading 'close')`
    # and exits 1 instead of shutting down cleanly
    # (which shows up as `Failed with result 'exit-code'` on every stop/restart).
    ''
      substituteInPlace $out/lib/node_modules/server/node_modules/@coko/server/src/startServer.js \
        --replace-quiet "await server.close()" \
        "if (server) await server.close()"
    ''
    # The websocket server registers an `async` connection listener without a catch.
    # `establishYjsConnection` rejects whenever the token is missing,
    # expired or belongs to a user that no longer exists
    # (`userExists` rethrows as `new Error(e)`, and `jwt.verify` throws directly),
    # and an unhandled rejection terminates the whole process on Node >= 15:
    # one stray client connection takes the API down with it.
    # Reject the socket instead.
    ''
      substituteInPlace $out/lib/node_modules/server/startWebSocketServer.js \
        --replace-quiet "      await establishYjsConnection(ws, req)" \
        "      await establishYjsConnection(ws, req).catch((e) => { console.error('websocket connection rejected:', e && e.message ? e.message : e); try { ws.close(1008, 'unauthorized') } catch (_) {} })"
    ''

    ''
      makeWrapper ${nodejs_22}/bin/node $out/bin/wax-server \
        --add-flags "$out/lib/node_modules/server/node_modules/.bin/coko-server" \
        --add-flags start \
        --set JAVA_HOME ${openjdk11}/lib/openjdk \
        --prefix PATH : ${
          lib.makeBinPath [
            imagemagick
            potrace
          ]
        }
    ''
  ];

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };
    # Seeded on first start by the module, which points `templates` at these local copies
    # (the packaged config points at gitlab.coko.foundation).
    inherit templates;
    tests = { inherit (nixosTests) wax; };
  };

  meta = {
    homepage = "https://github.com/Wax-Platform/Wax";
    description = "Wax Platform web server for collaborative document editing";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    platforms = lib.platforms.all;
    mainProgram = "wax-server";
  };
})
