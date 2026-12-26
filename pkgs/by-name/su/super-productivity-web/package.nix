{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  autoPatchelfHook,
  nix-update-script,
}:
let
  version = "20.4.0";
  # v20.4.0 is an annotated tag; this is its peeled commit.
  rev = "a675fd10994a5ebf259a026057a16590a153a584";

  src = fetchFromGitHub {
    owner = "super-productivity";
    repo = "super-productivity";
    inherit rev;
    hash = "sha256-ogBzAPG5QmI6FJO9DkyHMulhEIGVhFYAGqcr+p2KQf0=";
  };

  # packages/plugin-dev is a separate npm workspace with its own lockfile and
  # its own install (`packages/build-packages.js` runs `npm ci` there). Fetch its
  # dependencies as a second fixed-output derivation so the web build stays
  # offline, then drop its node_modules into the main source tree.
  pluginDevNodeModules = buildNpmPackage {
    pname = "super-productivity-web-plugin-dev-node-modules";
    inherit version src;
    sourceRoot = "source/packages/plugin-dev";
    nodejs = nodejs_24;
    npmDepsFetcherVersion = 2;
    npmDepsHash = "sha256-cJ2bYJ5gU9Hr2doJS95Gw40YGFGCAURv9MrzkP7JiDs=";
    npmRebuildFlags = [ "--ignore-scripts" ];
    dontNpmBuild = true;
    # The workspace symlinks point back into the main source tree, so they are
    # intentionally dangling inside this helper output. They resolve once
    # copied into packages/plugin-dev/node_modules during the main build.
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -a node_modules $out/node_modules
      runHook postInstall
    '';
  };
in
buildNpmPackage (finalAttrs: {
  pname = "super-productivity-web";
  inherit version src;

  __structuredAttrs = true;

  nodejs = nodejs_24;
  # The root lockfile includes workspace packages, which fetcher version 2
  # caches correctly.
  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-7UyOkaFDljaE1rPYQjY87QdPTn0P19kspmbK+MASd98=";
  npmRebuildFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  # Patch the bundled Dart Sass executable before the Angular build runs it;
  # the output only contains static web assets, so skip the fixup scan.
  dontAutoPatchelf = true;

  # Match the upstream Docker web build: the app only needs placeholder values
  # for these optional compile-time settings. WebDAV/sync-config environment
  # overrides are not injected here; upstream's placeholder
  # assets/sync-config-default-override.json is shipped unchanged, so the app
  # uses its built-in sync defaults.
  env = {
    GITHUB_SHA = rev;
    UNSPLASH_KEY = "DUMMY_UNSPLASH_KEY";
    UNSPLASH_CLIENT_ID = "DUMMY_UNSPLASH_CLIENT_ID";
  };

  buildPhase = ''
    runHook preBuild

    rm -rf packages/plugin-dev/node_modules
    cp -a ${pluginDevNodeModules}/node_modules packages/plugin-dev/node_modules
    chmod -R u+w packages/plugin-dev/node_modules
    touch packages/plugin-dev/node_modules/.package-lock.json

    # ts-patch wires the typia TypeScript transformer used by the Angular build;
    # upstream's prepare script runs this after npm ci --ignore-scripts.
    ./node_modules/.bin/ts-patch install
    autoPatchelf node_modules/@angular/build/node_modules/sass-embedded-linux-x64
    npm run buildFrontend:prodWeb

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/super-productivity-web
    cp -r dist/browser/. $out/share/super-productivity-web/
    runHook postInstall
  '';

  dontStrip = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Super Productivity production web frontend";
    homepage = "https://github.com/super-productivity/super-productivity";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    maintainers = with lib.maintainers; [ nimakalantar ];
    platforms = lib.platforms.linux;
  };
})
