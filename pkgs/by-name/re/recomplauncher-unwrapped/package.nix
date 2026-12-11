{
  lib,
  stdenv,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
  aws-lc,
=======
<<<<<<< HEAD
  aws-lc,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  aws-lc,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cargo-tauri,
  coreutils,
  glib-networking,
  gst_all_1,
  jq,
  libayatana-appindicator,
  libsoup_3,
  lsof,
  makeBinaryWrapper,
  nix-update-script,
  nodejs,
  pkg-config,
  rustPlatform,
  sdl3,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  util-linux,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  util-linux,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  webkitgtk_4_1,
  wrapGAppsHook3,
  writableTmpDirAsHomeHook,
  zstd,
  enableUnfree ? false,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "recomplauncher-unwrapped";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.95.0-beta.1";
=======
<<<<<<< HEAD
  version = "0.95.0-beta.1";
=======
  version = "0.95.0-beta.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.95.0-beta.2";
=======
  version = "0.95.0-beta.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "elripalda";
    repo = "RecompLauncher";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-cU2UXCqueEQeOqFIqby93A8uC6PiwTEPvZULd5juP0A=";
=======
<<<<<<< HEAD
    hash = "sha256-cU2UXCqueEQeOqFIqby93A8uC6PiwTEPvZULd5juP0A=";
=======
    hash = "sha256-uwonN/6I5vUr0bnx5MwePFP2YO2uJbw8doBl8gJCXKI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-uwonN/6I5vUr0bnx5MwePFP2YO2uJbw8doBl8gJCXKI=";
=======
    hash = "sha256-cU2UXCqueEQeOqFIqby93A8uC6PiwTEPvZULd5juP0A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    # register_all() writes a handler pointing at the store path
    ./skip-deep-link-registration.patch
    # UnRAR source is unfree
    ./make-unrar-optional.patch
  ];

  # tests call /usr/bin/true and /bin/sleep
  # tray icon library is loaded with dlopen
  # ad-hoc signing runs xattr, which isn't in the sandbox
  postPatch = ''
    substituteInPlace src-tauri/src/update_rollback_tests.rs \
      --replace-fail '"/usr/bin/true"' '"${lib.getExe' coreutils "true"}"'
    substituteInPlace tests/appimage-update.test.cjs \
      --replace-fail '/bin/sleep' '${lib.getExe' coreutils "sleep"}'
    substituteInPlace tests/release-id.test.cjs \
      --replace-fail '#!/usr/bin/env bash' '#!${stdenv.shell}'
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace "$cargoDepsCopy"/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail 'libayatana-appindicator3.so.1' '${libayatana-appindicator}/lib/libayatana-appindicator3.so.1'
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src-tauri/tauri.macos.conf.json \
      --replace-fail '"signingIdentity": "-"' '"signingIdentity": null'
  '';

  nativeBuildInputs = [
    cargo-tauri.hook
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    makeBinaryWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
    aws-lc
=======
<<<<<<< HEAD
    aws-lc
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    aws-lc
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    sdl3
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gstreamer
    libayatana-appindicator
    libsoup_3
    webkitgtk_4_1
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-AaC9QeQBk8TEb5AphqNzrUKiCfDAiC0S/F1IFYGsMgA=";
=======
<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-AaC9QeQBk8TEb5AphqNzrUKiCfDAiC0S/F1IFYGsMgA=";
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cargoHash = "sha256-g0zDj8Y6FpTxsMlF5TAAeeHLTRin+LEmx4NlHJmV/E8=";

  # system aws-lc aborts on OPENSSL_ia32cap before main, see pdfcraft
  preBuild = ''
    unset AWS_LC_SYS_USE_SYSTEM
  '';
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  cargoHash = "sha256-AaC9QeQBk8TEb5AphqNzrUKiCfDAiC0S/F1IFYGsMgA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # gamefiles test runs lsof on macOS
  nativeCheckInputs = [
    jq
    nodejs
    writableTmpDirAsHomeHook
  ]
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    util-linux
  ]
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    util-linux
  ]
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    lsof
  ];

  # copies /bin/sleep, a multi-call symlink on Nix
  # test fixture only has x64 Linux builds
  # hdiutil isn't in the Darwin sandbox
  # /etc can't be resolved in the Darwin sandbox
  checkFlags = [
    "--skip=tests::a_game_that_hands_off_keeps_counting_while_its_folder_runs"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    "--skip=tests::a_linux_install_is_offered_its_own_release"
    "--skip=tests::a_release_out_after_a_deleted_nightly_was_installed_is_offered"
    "--skip=tests::the_badge_check_and_updates_tab_share_one_rule"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=install::mac_archive_tests::a_disk_image_installs_its_app_and_leaves_the_applications_shortcut"
    "--skip=install::tests::links_that_point_nowhere_are_dropped"
    "--skip=prepare_env_tests::a_hand_off_that_only_uses_the_cpu_is_still_working"
  ]
  ++ lib.optionals (!enableUnfree) [
    "--skip=tests::take_pick_unpacks_a_rom_picked_in_a_rar"
  ];

  postCheck = ''
    node --test tests/*.test.cjs
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 src-tauri/icons/icon.png $out/share/icons/hicolor/512x512/apps/recomplauncher.png
    install -Dm644 src-tauri/icons/icon.svg $out/share/icons/hicolor/scalable/apps/recomplauncher.svg
  '';

  # notify-rust names notifications after the executable file
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir -p $out/libexec
    mv $out/bin/recomplauncher $out/libexec/recomplauncher
    makeWrapper $out/libexec/recomplauncher $out/bin/recomplauncher "''${gappsWrapperArgs[@]}"
  '';

  __darwinAllowLocalNetworking = true;
  buildAndTestSubdir = finalAttrs.cargoRoot;
  buildFeatures = lib.optionals enableUnfree [ "unrar" ];
  # link nixpkgs sdl3 instead of the vendored static build
  cargoPatches = [ ./use-system-sdl3.patch ];
  cargoRoot = "src-tauri";
  checkType = "debug";
  dontWrapGApps = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version=unstable"
    ];
  };

  meta = {
    description = "Launcher to find, install, update and play recompiled and decompiled PC games";
    homepage = "https://recomplauncher.com";
    changelog = "https://github.com/elripalda/RecompLauncher/releases/tag/${finalAttrs.src.tag}";
    license =
      with lib.licenses;
      if enableUnfree then
        AND [
          gpl3Plus
          unfreeRedistributable
        ]
      else
        gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux ++ [ "aarch64-darwin" ];
    mainProgram = "recomplauncher";
  };
})
