{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  coreutils,
  dejavu_fonts,
  fontconfig,
  freetype,
  git,
  gitMinimal,
  gnutar,
  gzip,
  libGL,
  libxcb,
  libxkbcommon,
  makeBinaryWrapper,
  makeFontsConf,
  nix-update-script,
  openssh,
  pkg-config,
  steam-run-free,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

let
  # Tests copy sleep to RimWorld. The multicall binary relies on argv[0],
  # so use a standalone executable.
  testCoreutils = coreutils.override { singleBinary = false; };
  # SteamCMD must be able to access paths created by RimStack in /tmp.
  externalRunner = steam-run-free.override { privateTmp = false; };
  # Keep Git's macOS Keychain credential helper.
  gitForMods = if stdenv.hostPlatform.isDarwin then git else gitMinimal;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rimstack";
  version = "1.2.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TheForgotten69";
    repo = "RimStack";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LlAtYwHUQgoVG+9PP4ghexfEvyaDqidiTsKqitFT5y4=";
  };

  cargoHash = "sha256-7XmStLxTFc+tnuhNgKa/MasIEAxUi3YVUvR5u9rNbVw=";

  patches = [
    ./disable-desktop-install.patch
    ./fix-compare-layout.patch
    ./steam-run.patch
  ];

  postPatch =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      substituteInPlace \
        crates/app/src/workspace/load_order/tests.rs \
        crates/core/src/sources/maintenance.rs \
        --replace-fail '"/bin/sleep"' '"${lib.getExe' testCoreutils "sleep"}"'
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # This load-order test uses the Linux-only made_up fixture.
      substituteInPlace crates/app/src/workspace/load_order/tests.rs \
        --replace-fail $'#[cfg(unix)]\n#[test]\nfn mods_activated_together' \
                       $'#[cfg(target_os = "linux")]\n#[test]\nfn mods_activated_together'
    '';

  nativeBuildInputs = [
    makeBinaryWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ pkg-config ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    fontconfig
    freetype
    libxcb
    libxkbcommon
  ];

  # The Nix Darwin SDK does not include the Metal shader compiler.
  buildFeatures = lib.optionals stdenv.hostPlatform.isDarwin [ "gpui_platform/runtime_shaders" ];

  nativeCheckInputs = [
    gitForMods
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ (lib.getBin fontconfig) ];

  preCheck = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchShebangs --build tools/fixture-game.sh tools/fixture-downloads.sh
    export FONTCONFIG_FILE="${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}"
  '';

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # This test compares path spelling on a case-insensitive filesystem.
    "--skip=rimworld::about::tests::about_is_located_whatever_its_case"
    # These tests use Linux installation paths with the host's OS detection.
    "--skip=rimworld::paths::tests::game_in_a_second_library_is_found_and_symlinked_roots_count_once"
    "--skip=rimworld::paths::tests::library_listing_the_app_beats_a_stale_copy"
    "--skip=rimworld::paths::tests::native_install_is_found"
    "--skip=rimworld::paths::tests::proton_settings_are_found"
    "--skip=rimworld::paths::tests::steam_s_list_of_libraries_is_read_from_either_place_it_keeps_it"
    # SteamCMD is disabled upstream on macOS.
    "--skip=sources::redownload::tests::a_download_is_taken_from_this_run_s_own_folder_when_steamcmd_says_it_succeeded"
    "--skip=sources::redownload::tests::an_earlier_download_left_in_the_scratch_is_not_taken_for_a_failed_one"
    "--skip=sources::redownload::tests::one_run_tells_each_item_s_own_outcome"
    "--skip=sources::redownload::tests::only_a_number_is_asked_of_steamcmd"
    "--skip=sources::redownload::tests::steamcmd_is_run_with_a_home_of_its_own_never_the_user_s"
    # These tests initialize AppKit on a Cargo test thread.
    "--skip=jobs::tests::a_wait_starts_again_when_the_lane_is_asked_again"
    "--skip=jobs::tests::an_answer_asked_again_meanwhile_is_dropped"
    "--skip=jobs::tests::quiet_waits_asked_in_a_burst_end_once_after_the_last"
    "--skip=ui::counts::tests::a_change_draws_again_the_views_that_read_the_counts_alone"
    "--skip=ui::fork_tests::a_cached_view_updated_without_notice_is_not_drawn_again_with_the_view_around_it"
    "--skip=ui::fork_tests::a_notified_view_is_drawn_again_alone"
    "--skip=ui::fork_tests::a_refresh_asked_while_drawn_is_dropped_and_redraw_after_is_not"
    "--skip=ui::fork_tests::a_task_dropped_never_finishes"
    "--skip=ui::fork_tests::a_view_not_notified_is_not_drawn_again_with_the_view_around_it"
    "--skip=ui::layout_checks::the_hint_is_let_go_on_a_press_a_key_or_the_wheel"
    "--skip=ui::layout_checks::the_mods_tab_fits_the_first_window_at_every_text_size"
    "--skip=ui::layout_checks::the_mods_tab_fits_the_smallest_window_at_every_text_size"
    "--skip=ui::layout_checks::the_status_bar_tells_the_first_line_of_the_tip_pointed_at"
    "--skip=ui::settings::tests::a_choice_of_many_ends_before_the_way_back_to_its_default"
    "--skip=ui::settings::tests::every_part_of_settings_fits_at_every_text_size"
    "--skip=ui::thumbs::tests::rows_ahead_wait_behind_the_rows_in_view_and_gain_a_view_once_shown"
    "--skip=ui::widget_tests::a_view_that_asks_while_it_is_drawn_is_drawn_again_after"
    # The test sends Ctrl+F on Darwin, where the application uses Cmd+F.
    "--skip=ui::mods::tests::typing_in_the_filter_narrows_both_lists_and_clearing_it_shows_all"
    # The render loop can advance the scroll before the immediate assertion.
    "--skip=ui::mods::tests::a_wheel_notch_glides_three_lines_down"
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 crates/app/assets/rimstack.desktop $out/share/applications/rimstack.desktop
    # A single main category keeps the launcher from appearing twice.
    substituteInPlace $out/share/applications/rimstack.desktop \
      --replace-fail 'Categories=Game;Utility;' 'Categories=Game;'
    install -Dm644 crates/app/assets/rimstack.svg $out/share/icons/hicolor/scalable/apps/rimstack.svg
  '';

  postFixup =
    let
      wrapperArgs = [
        "--prefix"
        "PATH"
        ":"
        (lib.makeBinPath (
          [ gitForMods ]
          ++ lib.optionals stdenv.hostPlatform.isLinux [
            fontconfig
            gnutar
            gzip
            openssh
            xdg-utils
          ]
        ))
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [
        "--set"
        "RIMSTACK_LAUNCHER"
        (lib.getExe externalRunner)
      ];
    in
    lib.optionalString stdenv.hostPlatform.isLinux ''
      # GPUI loads the graphics backends dynamically.
      patchelf --add-rpath ${
        lib.makeLibraryPath [
          libGL
          vulkan-loader
          wayland
        ]
      } "$out/bin/rimstack"
    ''
    + ''
      wrapProgram "$out/bin/rimstack" ${lib.escapeShellArgs wrapperArgs}
    '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast mod manager for RimWorld";
    homepage = "https://github.com/TheForgotten69/RimStack";
    changelog = "https://github.com/TheForgotten69/RimStack/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      neolouker
      adda
    ];
    mainProgram = "rimstack";
    platforms = [ "x86_64-linux" ] ++ lib.platforms.darwin;
  };
})
