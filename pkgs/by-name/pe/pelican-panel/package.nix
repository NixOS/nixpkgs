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
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "pelican";
    repo = "panel";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7NXqwQ1LDf5LCrmewV2y5+yFSQTtolH9O80SKqmTtF0=";
  };

  nativeBuildInputs = [
    nodejs
    yarnConfigHook
  ];

  vendorHash = "sha256-GfAHR3M7ufotPL3JKa2GNiiSqt6JvY6ly2HnWwWqor0=";

  # Disable plugin page until support is added in NixOS module
  patches = lib.optional (!enablePlugins) ./disable-plugin-page.patch;

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/yarn.lock";
    hash = "sha256-y5f9zHFAtM+b//FN/soQN0adrBmDeIldK2ueub4zDf8=";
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
