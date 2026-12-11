{
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  alsa-lib,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  alsa-lib,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cargo-tauri,
  desktop-file-utils,
  fetchFromGitHub,
  fetchYarnDeps,
  glib,
  gtk3,
  libayatana-appindicator,
  lib,
  nix-update-script,
  nodejs,
  openssl,
  pkg-config,
  rustPlatform,
  sqlite,
  webkitgtk_4_1,
  yarnConfigHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "noriskclient-launcher-unwrapped";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.6.31";
=======
<<<<<<< HEAD
  version = "0.6.31";
=======
  version = "0.6.32";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.6.32";
=======
  version = "0.6.31";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "NoRiskClient";
    repo = "noriskclient-launcher";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-nT7pShX4EO6n/RMbE8LRDAWLzLQzGf/9N3EoSNwHSTc=";
=======
<<<<<<< HEAD
    hash = "sha256-nT7pShX4EO6n/RMbE8LRDAWLzLQzGf/9N3EoSNwHSTc=";
=======
    hash = "sha256-pz8hFafP1DwgivA+wD8uyCV/W+RoKGfalTzii6m140o=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-pz8hFafP1DwgivA+wD8uyCV/W+RoKGfalTzii6m140o=";
=======
    hash = "sha256-nT7pShX4EO6n/RMbE8LRDAWLzLQzGf/9N3EoSNwHSTc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/yarn.lock";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-qXAorelPZzL4nqY3of54Mna69J8aULOVLc0vMkd7vfU=";
=======
<<<<<<< HEAD
    hash = "sha256-qXAorelPZzL4nqY3of54Mna69J8aULOVLc0vMkd7vfU=";
=======
    hash = "sha256-I5DKzbeVFWgqpVbWcSN1rLdc8Z9L4KpTMFHhhQA52Tk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-I5DKzbeVFWgqpVbWcSN1rLdc8Z9L4KpTMFHhhQA52Tk=";
=======
    hash = "sha256-qXAorelPZzL4nqY3of54Mna69J8aULOVLc0vMkd7vfU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    # The tauri.conf.json is configured to build multiple apps. We don't want that here.
    ./disable-bundling.patch

    # Make the launcher find java from PATH, instead of downloading its own, which is not going to work on NixOS.
    ./java-from-path.patch
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======

    # Make the launcher not update itself, as it would try to install a .deb package with dpkg.
    ./disable-self-update.patch
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======

    # Make the launcher not update itself, as it would try to install a .deb package with dpkg.
    ./disable-self-update.patch
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  postPatch = ''
    substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail "libayatana-appindicator3.so.1" "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-/5WBWzz8PQb5HMJsaybpbeoMUjAomlgivoIsLHxxJ2A=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-/5WBWzz8PQb5HMJsaybpbeoMUjAomlgivoIsLHxxJ2A=";
=======
  cargoHash = "sha256-fKs1SoFTxQlRzmBAukVucsNWgehkseFF0m+mYtsI75U=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-fKs1SoFTxQlRzmBAukVucsNWgehkseFF0m+mYtsI75U=";
=======
  cargoHash = "sha256-/5WBWzz8PQb5HMJsaybpbeoMUjAomlgivoIsLHxxJ2A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  nativeBuildInputs = [
    cargo-tauri.hook
    desktop-file-utils
    nodejs
    pkg-config
    yarnConfigHook
  ];

  buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    alsa-lib
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    alsa-lib
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    glib
    gtk3
    libayatana-appindicator
    openssl
    sqlite
    webkitgtk_4_1
  ];

  postInstall = ''
    desktop-file-edit \
      --set-name "NoRiskClient Launcher" \
      --set-comment "Launcher for NoRiskClient" \
      --set-key="Categories" --set-value="Game" \
      --set-key="Keywords" --set-value="nrc;minecraft;mc;" \
        $out/share/applications/NoRisk\ Launcher.desktop
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======

    install -Dm644 packaging/gg.norisk.NoRiskClientLauncherV3.metainfo.xml -t $out/share/metainfo
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======

    install -Dm644 packaging/gg.norisk.NoRiskClientLauncherV3.metainfo.xml -t $out/share/metainfo
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  # Tests will fail to link and will error on a lot of undefined symbols.
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/NoRiskClient/noriskclient-launcher/blob/v3/changelogs/${finalAttrs.version}.md";
    description = "Minecraft Launcher for NoRisk Client";
    homepage = "https://norisk.gg";
    license = lib.licenses.gpl3Only;
    longDescription = ''
      An easy way to launch the NoRisk Client, create modpacks,
      manage content for Minecraft, and much more - written in tauri.
    '';
    maintainers = with lib.maintainers; [ hythera ];
    mainProgram = "noriskclient-launcher-v3";
    platforms = lib.platforms.linux;
  };
})
