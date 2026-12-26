{
  lib,
  stdenvNoCC,
  buildPackages,
  komodo,
  nodejs_26,
  npmHooks,
  fetchNpmDeps,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "${komodo.pname}-ui";
  inherit (komodo) version src;

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/ui";
    hash = "sha256-RdUK+NxLTZQiHHIc57Gaew0Xd/WfXOOetDJtJzf3meM=";
  };

  # The UI links `komodo_client` from client/core/ts, which has its own lockfile.
  clientNpmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-client-npm-deps";
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/client/core/ts";
    hash = "sha256-lLUVET8cxW8MRVLvRsUVHvIVAuiN7Z8fnAfLNkRVjKw=";
  };

  npmRoot = "ui";

  nativeBuildInputs = [
    nodejs_26
    (npmHooks.override { nodejs = nodejs_26; }).npmConfigHook
  ];

  preConfigure = ''
    npmRoot=client/core/ts npmDeps=$clientNpmDeps npmConfigHook
  '';

  buildPhase = ''
    runHook preBuild

    (cd client/core/ts && npm run build)

    # sass-embedded ships a prebuilt Dart binary that cannot run in the sandbox.
    substituteInPlace ui/node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' \
        'compilerCommand = (() => { return ["${lib.getExe buildPackages.dart-sass}"];'

    (cd ui && npm run build)

    runHook postBuild
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    (cd ui && npm test)

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    cp -r ui/dist $out

    runHook postInstall
  '';

  meta = {
    description = "Web UI served by Komodo Core";
    inherit (komodo.meta) homepage changelog maintainers;
    license = lib.licenses.gpl3Plus;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
