{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  nodejs,
  python3,
}:

let
  buildNodejs = nodejs.__spliced.buildHost or nodejs;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rea-node-pty";
  version = "1.1.0";

  # The npm loader uses Lydell's fork version, which differs from
  # the version of the Microsoft release with the same number.
  src = fetchFromGitHub {
    owner = "lydell";
    repo = "node-pty";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X4pPLcLm15Bb7ooYTGmhme/x0JWjAcEwy9YdFJkaRcg=";
  };

  # Use the headers from the fork's yarn.lock.
  nodeAddonApi = fetchurl {
    url = "https://registry.npmjs.org/node-addon-api/-/node-addon-api-7.1.0.tgz";
    hash = "sha256-jmIfFQZ4sYMiXDlMD6ynM4OW60+mILRHuImV+JkK9SI=";
  };

  strictDeps = true;
  nativeBuildInputs = [
    nodejs
    python3
  ];

  configurePhase = ''
    runHook preConfigure
    node -e '
      if (require("./package.json").forkVersion !== process.argv[1])
        throw new Error("Unexpected PTY fork version");
    ' "${finalAttrs.version}"
    mkdir -p node_modules/node-addon-api
    tar -xf "$nodeAddonApi" -C node_modules/node-addon-api --strip-components=1
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    # Use the npm-bundled node-gyp with Nixpkgs' Darwin sandbox fallback.
    node "${buildNodejs}/lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js" \
      rebuild --nodedir="${nodejs}" --arch="${stdenv.hostPlatform.node.arch}"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 build/Release/pty.node "$out/pty.node"
    install -Dm644 LICENSE "$out/share/licenses/node-pty/LICENSE"
    install -Dm644 node_modules/node-addon-api/LICENSE.md "$out/share/licenses/node-addon-api/LICENSE.md"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    install -m755 build/Release/spawn-helper "$out/spawn-helper"
  ''
  + ''
    runHook postInstall
  '';

  meta.license = lib.licenses.mit;
})
