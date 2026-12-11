{
  nixosTests,
  fetchFromGitHub,
  fetchYarnDeps,
  lib,
  nodejs,
  php85,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  php85Packages,
  stdenvNoCC,
  yarnConfigHook,
  nix-update-script,
  dataDir ? "/var/lib/pelican-panel",
  enablePlugins ? false,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  name = "${finalAttrs.pname}-${finalAttrs.version}";

  pname = "pelican-panel";
  version = "1.0.0-rc.5";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  yarnConfigHook,
  dataDir ? "/var/lib/pelican-panel",
  enablePlugins ? false,
}:
php85.buildComposerProject2 (finalAttrs: {
  pname = "pelican-panel";
  version = "1.0.0";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  php85Packages,
  stdenvNoCC,
  yarnConfigHook,
  nix-update-script,
  dataDir ? "/var/lib/pelican-panel",
  enablePlugins ? false,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  name = "${finalAttrs.pname}-${finalAttrs.version}";

  pname = "pelican-panel";
  version = "1.0.0-rc.5";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "pelican";
    repo = "panel";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-dcKw8pEfLNj0twWbmTykag7GNAJuTmLehaXpgwvJcaQ=";
  };

  buildInputs = [ php85 ];

  nativeBuildInputs = [
    nodejs
    php85.composerHooks2.composerInstallHook
    php85Packages.composer
    yarnConfigHook
  ];

  composerVendor = php85.mkComposerVendor {
    inherit (finalAttrs)
      name
      pname
      src
      version
      vendorHash
      ;
    strictDeps = true;
  };

  vendorHash = "sha256-tGdFsF4ONYpQH8AfVrBfBPMMzS8n6Cdm12iw9Iy9U+M=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-7NXqwQ1LDf5LCrmewV2y5+yFSQTtolH9O80SKqmTtF0=";
  };

  nativeBuildInputs = [
    nodejs
    yarnConfigHook
  ];

  vendorHash = "sha256-GfAHR3M7ufotPL3JKa2GNiiSqt6JvY6ly2HnWwWqor0=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-dcKw8pEfLNj0twWbmTykag7GNAJuTmLehaXpgwvJcaQ=";
  };

  buildInputs = [ php85 ];

  nativeBuildInputs = [
    nodejs
    php85.composerHooks2.composerInstallHook
    php85Packages.composer
    yarnConfigHook
  ];

  composerVendor = php85.mkComposerVendor {
    inherit (finalAttrs)
      name
      pname
      src
      version
      vendorHash
      ;
    strictDeps = true;
  };

  vendorHash = "sha256-tGdFsF4ONYpQH8AfVrBfBPMMzS8n6Cdm12iw9Iy9U+M=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Updates the version reported in the app
    substituteInPlace $out/config/app.php \
      --replace-fail "'version' => 'canary'" "'version' => '${finalAttrs.version}'"

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  passthru = {
    php = php85;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    updateScript = nix-update-script {
      extraArgs = [ "--version=unstable" ];
    };

<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
