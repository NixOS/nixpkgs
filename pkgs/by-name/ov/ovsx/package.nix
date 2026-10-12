{
  lib,
  stdenv,
  fetchFromGitHub,
  substitute,
  yarn-berry_4,
  nodejs,
  makeWrapper,
  versionCheckHook,
  nix-update-script,
}:

let
  yarn-berry = yarn-berry_4;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ovsx";
  version = "1.5.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "eclipse-openvsx";
    repo = "openvsx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P6BsvsobNINASEo2BYmwDRB+ma3/9XLW/XyhIr7QWAw=";
    rootDir = "cli";
  };

  missingHashes = ./missing-hashes.json;
  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-LDl/SrRkzK4jOZZzkskq7NWagjJCCqRNWgGl0fBNNd0=";
  };

  buildInputs = [ nodejs ];

  nativeBuildInputs = [
    makeWrapper
    nodejs
    yarn-berry.yarnBerryConfigHook
    yarn-berry.yarn-berry-offline
  ];

  buildPhase = ''
    runHook preBuild

    yarn run prepare
    # Re-install deps to only include production dependencies
    YARN_IGNORE_PATH=1 yarn workspaces focus --all --production

    runHook postBuild
  '';

  installPhase = ''
    mkdir -p $out/lib/ovsx
    cp -r bin $out/lib/ovsx
    cp -r lib $out/lib/ovsx
    cp -r package.json $out/lib/ovsx
    cp -r node_modules $out/lib/ovsx

    substituteInPlace $out/lib/ovsx/bin/ovsx --replace-fail '../lib/main.js' "$out/lib/ovsx/lib/main.js"

    makeWrapper $out/lib/ovsx/bin/ovsx $out/bin/ovsx
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^v(\\d+\\.\\d+\\.\\d+)$"
      ];
    };
  };

  meta = {
    homepage = "https://github.com/eclipse-openvsx/openvsx/tree/main/cli";
    description = "Command line interface for Eclipse Open VSX";
    maintainers = with lib.maintainers; [ chvp ];
    license = lib.licenses.epl20;
    mainProgram = "ovsx";
  };
})
