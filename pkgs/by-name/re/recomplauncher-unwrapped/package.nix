{
  lib,
  stdenv,
  fetchFromGitHub,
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
  perl,
  pkg-config,
  rustPlatform,
  sdl3,
  util-linux,
  webkitgtk_4_1,
  wrapGAppsHook3,
  writableTmpDirAsHomeHook,
  zstd,
  enableUnfree ? false,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "recomplauncher-unwrapped";
  version = "0.95.0-beta.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "elripalda";
    repo = "RecompLauncher";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xKRK/vdWnuLbqPDCvkCVinReQnb4QtfRVtSnFu7Ga2E=";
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
    substituteInPlace src-tauri/src/game_tree.rs \
      --replace-fail 'symlink("/bin/sh", &game)' 'symlink("${stdenv.shell}", &game)'
    substituteInPlace src-tauri/src/lib.rs \
      --replace-fail '"{}:/usr/bin:/bin"' "\"{}:$PATH\"" \
      --replace-fail 'cp /bin/sh wine64' 'cp ${stdenv.shell} wine64'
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

  cargoHash = "sha256-m8CIlCTyQKOGI7nSeOUiG0bPb3jOCAMTmVULTaBzcAA=";

  # system aws-lc aborts on OPENSSL_ia32cap before main, see pdfcraft
  preBuild = ''
    unset AWS_LC_SYS_USE_SYSTEM
  '';

  # gamefiles test runs lsof on macOS
  nativeCheckInputs = [
    jq
    nodejs
    perl
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    util-linux
  ]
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
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--skip=game_tree::tests::only_the_program_from_a_folder_reached_through_a_link_is_ended"
    "--skip=game_tree::tests::only_the_program_from_a_folder_reached_through_a_link_is_found"
    "--skip=tests::a_link_to_a_folder_near_the_top_is_no_games_folder"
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
