{
  nixosTests,
  fetchFromGitHub,
  fetchYarnDeps,
  lib,
  nodejs,
  php85,
  yarnConfigHook,
  dataDir ? "/var/lib/pelican-panel",
  enablePlugins ? false,
}:
php85.buildComposerProject2 (finalAttrs: {
  pname = "pelican-panel";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "pelican";
    repo = "panel";
    tag = "v${finalAttrs.version}";
    hash = "sha256-U9Iw+bGKzlOeZsDqe+qjfBGT0i5F2tV+ujZhoBKT/28=";
  };

  nativeBuildInputs = [
    nodejs
    yarnConfigHook
  ];

  vendorHash = "sha256-WYfvq6cDF8cI7WyrMppNxTSy4JtGLpgnDExvhbjQbjs=";

  # Disable plugin page until support is added in NixOS module
  patches = lib.optional (!enablePlugins) ./disable-plugin-page.patch;

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/yarn.lock";
    hash = "sha256-KpFf6OvebtZg7dMNzbGuaRvLFFXwcC+yMtAiwXP1hjM=";
  };

  installPhase = ''
    runHook preInstall

    yarn run build

    cp -r public/build $out/share/php/pelican-panel/public

    chmod -R u+w $out/share
    mv $out/share/php/pelican-panel/* $out/

    rm -rf $out/share $out/plugins $out/storage $out/bootstrap/cache
    ln -s ${dataDir}/.env $out/.env
    ln -s ${dataDir}/plugins $out/plugins
    ln -s ${dataDir}/bootstrap/cache $out/bootstrap/cache
    ln -s ${dataDir}/storage $out/storage

    # Updates the version reported in the app
    substituteInPlace $out/config/app.php \
      --replace-fail "'version' => 'canary'" "'version' => '${finalAttrs.version}'"

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  passthru = {
    php = php85;
    tests = {
      inherit (nixosTests) pelican-panel;
    };
  };

  meta = {
    description = "Free game server control panel offering high flying security";
    changelog = "https://github.com/pelican/panel/releases/tag/v${finalAttrs.version}";
    homepage = "https://pelican.dev";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      oskardotglobal
      Svenum
      keenanweaver
      nullcube
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
