{
  lib,
  stdenv,
  yarn-berry_3,
  nodejs,
  python3,
  writableTmpDirAsHomeHook,
  jupyterlite,
}:
let
  yarn-berry = yarn-berry_3;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "jupyterlite-app";
  inherit (jupyterlite) src version;

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-3mTP/VXPGQ9K4ONGN5aeFx4Tq4oanaJT30FYxD+belc=";
  };

  nativeBuildInputs = [
    nodejs
    python3
    python3.pkgs.jupyter-builder # jlpm
    writableTmpDirAsHomeHook
    yarn-berry
    yarn-berry.yarnBerryConfigHook
  ];

  buildPhase = ''
    runHook preBuild

    yarn build:prod
    pushd app
    yarn pack --out "jupyterlite-app-${finalAttrs.version}.tgz"
    popd

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/jupyter/lite
    cp "app/jupyterlite-app-${finalAttrs.version}.tgz" $out/share/jupyter/lite/

    runHook postInstall
  '';

  meta = {
    description = "Prebuilt static assets for JupyterLite";
    homepage = "https://github.com/jupyterlite/jupyterlite";
    changelog = "https://github.com/jupyterlite/jupyterlite/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    teams = with lib.teams; [
      ngi
      jupyter
    ];
    platforms = nodejs.meta.platforms;
  };
})
