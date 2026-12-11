{
  lib,
  stdenv,
  fetchFromGitHub,
  bzip2,
  cargo-tauri,
  cmake,
  dbus,
  fetchPnpmDeps,
  flatpak,
  glib-networking,
  libayatana-appindicator,
  nix-update-script,
  nodejs,
  pkg-config,
  pnpmConfigHook,
  pnpm_10,
  rustPlatform,
  webkitgtk_4_1,
  wrapGAppsHook3,
  withFlatpak ? stdenv.hostPlatform.isLinux,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "quiver-launcher-unwrapped";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.2.1";
=======
<<<<<<< HEAD
  version = "4.2.1";
=======
  version = "4.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.3.0";
=======
  version = "4.2.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tgeorgiadis";
    repo = "quiver-launcher";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ss+xJzFCZuAfe+4Hu0yEGW4T+3fc/7BO8Q03bPPHcbc=";
=======
<<<<<<< HEAD
    hash = "sha256-ss+xJzFCZuAfe+4Hu0yEGW4T+3fc/7BO8Q03bPPHcbc=";
=======
    hash = "sha256-xCIzcmq/OcHfg/NzF53fmtaO1SSDYfyDH5PeN/734C8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-xCIzcmq/OcHfg/NzF53fmtaO1SSDYfyDH5PeN/734C8=";
=======
    hash = "sha256-ss+xJzFCZuAfe+4Hu0yEGW4T+3fc/7BO8Q03bPPHcbc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    cmake
    nodejs
    pkg-config
    pnpmConfigHook
    pnpm_10
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ];

  buildInputs = [
    bzip2
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    dbus
    glib-networking
    libayatana-appindicator
    webkitgtk_4_1
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-is7HvnctRkEGlqNFswb/zSoguVl/6JuCUCQU4lrW73Q=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-is7HvnctRkEGlqNFswb/zSoguVl/6JuCUCQU4lrW73Q=";
=======
  cargoHash = "sha256-D49+i1nlmqNVXs4Hh8k/uARDDhT4Kjt+mrknpF69tjY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-D49+i1nlmqNVXs4Hh8k/uARDDhT4Kjt+mrknpF69tjY=";
=======
  cargoHash = "sha256-is7HvnctRkEGlqNFswb/zSoguVl/6JuCUCQU4lrW73Q=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=install::tests::installs_the_app_in_a_real_disk_image"
    "--skip=port_prepare::tests::picks_a_program_for_this_system_and_finds_a_renamed_appimage"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    "--skip=update::tests::checks_a_mac_apps_signature"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "--skip=update::tests::checks_a_mac_apps_signature"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  postCheck = ''
    pnpm test
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    rm -r $out/share/applications $out/share/icons
    install -Dm644 apps/launcher/flatpak/com.quiverlauncher.QuiverLauncher.desktop -t $out/share/applications
    install -Dm644 apps/launcher/flatpak/com.quiverlauncher.QuiverLauncher.metainfo.xml -t $out/share/metainfo
    install -Dm644 apps/launcher/src-tauri/icons/32x32.png $out/share/icons/hicolor/32x32/apps/com.quiverlauncher.QuiverLauncher.png
    install -Dm644 apps/launcher/src-tauri/icons/128x128.png $out/share/icons/hicolor/128x128/apps/com.quiverlauncher.QuiverLauncher.png
    install -Dm644 apps/launcher/src-tauri/icons/128x128@2x.png $out/share/icons/hicolor/256x256/apps/com.quiverlauncher.QuiverLauncher.png
  '';

  preFixup = lib.optionalString withFlatpak ''
    gappsWrapperArgs+=(
      --suffix PATH : ${lib.makeBinPath [ flatpak ]}
    )
  '';

  __darwinAllowLocalNetworking = true;
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoRoot = "apps/launcher/src-tauri";
  checkType = "debug";
  dontUseCmakeConfigure = true;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 5;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-3Jxq6fdpfG5r5tExEgBpKxYRhiJVIOHdQHbzTxU20T8=";
=======
<<<<<<< HEAD
    hash = "sha256-3Jxq6fdpfG5r5tExEgBpKxYRhiJVIOHdQHbzTxU20T8=";
=======
    hash = "sha256-vmJF7FrEqBmmRWB10ZsP43+VzubATqqFWdTbWWwxbK8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-vmJF7FrEqBmmRWB10ZsP43+VzubATqqFWdTbWWwxbK8=";
=======
    hash = "sha256-3Jxq6fdpfG5r5tExEgBpKxYRhiJVIOHdQHbzTxU20T8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pnpm = pnpm_10;
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Launcher for downloading, installing, and running apps from GitHub and GitLab releases";
    longDescription = ''
      Quiver Launcher downloads, installs, and updates apps and game ports
      from GitHub and GitLab releases. It keeps a personal library with tag
      filters, browses the quiverlauncher.com catalog, manages mods from
      Thunderstore and GameBanana, and runs Windows-only releases on Linux
      through Wine, Proton, or a custom command.

      On Linux, use the `quiver-launcher` package. AppImages
      cannot mount themselves inside it, so on NixOS enable
      `programs.appimage.binfmt = true;` to run them through appimage-run.
    '';
    homepage = "https://quiverlauncher.com";
    changelog = "https://github.com/tgeorgiadis/quiver-launcher/releases/tag/${finalAttrs.src.tag}";
    license =
      with lib.licenses;
      AND [
        bsl11
        unfreeRedistributable
      ];
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.unix;
    mainProgram = "quiver-launcher";
  };
})
