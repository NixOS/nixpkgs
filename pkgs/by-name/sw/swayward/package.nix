{
  # core functions
  lib,
  fetchFromGitHub,
  rustPlatform,

  # nativeBuildInputs
  installShellFiles,
  pkg-config,

  # buildInputs
  cairo,
  dbus,
  eudev,
  libdisplay-info_0_3,
  libgbm,
  libglvnd,
  libinput,
  libxkbcommon,
  pango,
  pipewire,
  python3,
  seatd,
  systemdLibs,
  wayland,

  # nativeCheckInputs
  mesa,

  # nativeInstallCheckInputs
  versionCheckHook,

  # passthru
  nix-update-script,

  # features
  withDbus ? true,
  withDinit ? false,
  withScreencastSupport ? true,
  withSystemd ? true,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "swayward";
  version = "26.12.2";

  src = fetchFromGitHub {
    owner = "swayward-wm";
    repo = "swayward";
    tag = "swayward-v${finalAttrs.version}";
    hash = "sha256-yHpplc9KigosnPsLNxTLVvzzeeH9M4H2bNjjXS5SraA=";
  };

  cargoHash = "sha256-mFokMlTeO6qZCd67D/2pwIoMrVF9A2d/zssY05878tA=";

  __structuredAttrs = true;
  strictDeps = true;

  postPatch = ''
    patchShebangs resources/swayward-session contrib/sway-to-kdl
    substituteInPlace resources/swayward.service \
      --replace-fail 'ExecStart=swayward' "ExecStart=$out/bin/swayward"
  '';

  nativeBuildInputs = [
    installShellFiles
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    cairo
    libdisplay-info_0_3
    libgbm
    libglvnd
    libinput
    libxkbcommon
    pango
    python3
    seatd
    wayland
  ]
  # Cargo features `systemd` and `xdp-gnome-screencast` both imply `dbus`
  ++ lib.optional (withDbus || withScreencastSupport || withSystemd) dbus
  ++ lib.optional withScreencastSupport pipewire
  ++ [ (if withSystemd then systemdLibs else eudev) ];

  buildFeatures =
    lib.optional withDbus "dbus"
    ++ lib.optional withDinit "dinit"
    ++ lib.optional withScreencastSupport "xdp-gnome-screencast"
    ++ lib.optional withSystemd "systemd";
  buildNoDefaultFeatures = true;
  cargoBuildFlags = [
    "--package"
    "swayward"
    "--package"
    "swayward-ipc"
  ];

  nativeCheckInputs = [
    # Software EGL for the rendering tests
    mesa.llvmpipeHook
    # Runs contrib/sway-to-kdl
    python3
  ];

  checkFlags = [
    # Require a checkout of the sway-ipc-oracle repository, which upstream fetches over the network
    "--skip=tests::i3_conformance::docs_checks::coverage_data_validates_completely"
    "--skip=tests::i3_conformance::harness_tests::harness_does_not_convert_wrong_named_assertions_into_skips"
    "--skip=tests::i3_conformance::harness_tests::harness_skips_only_i3_invalid_criteria_wording"
    "--skip=tests::i3_conformance::harness_tests::harness_xcb_xkb_guard_does_not_depend_on_the_host"
    "--skip=tests::i3_conformance::manifest::passing_manifest_is_sorted_and_unique"
    "--skip=tests::i3_conformance::runner::i3_conformance_runner"
    "--skip=tests::ipc::binding_modes_switch_binds_emit_events_and_list_over_ipc"
    "--skip=tests::ipc::captured_window_map_sequences_pin_focus_order_and_multiplicity"
    "--skip=tests::ipc::captured_workspace_event_sequences_pin_order_and_multiplicity"
    "--skip=tests::ipc::close_event_matches_captured_sway_schema_before_removal"
    "--skip=tests::ipc::closing_last_window_removes_inactive_named_workspace_from_ipc"
    "--skip=tests::ipc::directional_move_emits_one_settled_sway_move_event"
    "--skip=tests::ipc::floating_stacking_and_focus_match_sway_before_and_after_raise"
    "--skip=tests::ipc::get_inputs_and_seats_return_sway_schema_and_values"
    "--skip=tests::ipc::get_tree_node_keys_all_appear_in_sway_fixtures"
    "--skip=tests::ipc::libinput_object_has_every_sway_field_for_touchpads_and_mice"
    "--skip=tests::ipc::live_floating_tree_matches_sway_roles"
    "--skip=tests::ipc::live_get_tree_matches_sway_schema_and_values"
    "--skip=tests::ipc::live_ipc_focus_matches_sway_mru_arrays"
    "--skip=tests::ipc::live_ipc_percent_matches_sway_parent_shares"
    "--skip=tests::ipc::live_ipc_rectangle_roles_match_sway_relationships"
    "--skip=tests::ipc::live_workspace_output_and_marks_match_sway"
    "--skip=tests::ipc::mark_event_matches_captured_sway_schema"
    "--skip=tests::ipc::marks_round_trip_through_commands_get_marks_and_tree"
    "--skip=tests::ipc::normalized_fixture_comparison_rejects_every_retained_value"
    "--skip=tests::ipc::reload_rereads_config_and_emits_the_sway_workspace_event"
    "--skip=tests::ipc::reloaded_gap_defaults_do_not_change_an_existing_workspace"
    "--skip=tests::ipc::tree_fixture_comparators_reject_a_missing_or_extra_child"
    "--skip=tests::ipc::tree_fixture_comparison_rejects_every_rectangle_coordinate"
    "--skip=tests::ipc::workspace_focus_spans_tiled_and_floating_children"
    "--skip=tests::ipc::workspace_move_event_matches_sway_shape"
    "--skip=tests::ipc::workspace_rename_event_matches_sway_shape"
    "--skip=tests::ipc::workspace_urgency_event_matches_sway_shape"
    "--skip=tests::ipc::workspace_window_and_mode_events_match_sway_shapes"
    # Assert that the scratch directory is in /var/tmp or outside of $TMPDIR
    "--skip=ipc::server::tests::test_socket_paths_are_unique_and_avoid_tmpfs"
    "--skip=tests::i3_conformance::manifest::i3_scratch_defaults_off_tmpfs_and_removes_its_whole_directory"
    "--skip=tests::ipc::two_ipc_fixtures_get_distinct_live_sockets"
  ];

  preCheck = ''
    export XDG_RUNTIME_DIR=$(mktemp -d)
    # Defaults to /var/tmp, which the sandbox does not have
    export SWAYWARD_TEST_TMPDIR=$(mktemp -d)
  '';

  postInstall = ''
    installShellCompletion --cmd swayward \
      --bash <($out/bin/swayward completions bash) \
      --fish <($out/bin/swayward completions fish) \
      --nushell <($out/bin/swayward completions nushell) \
      --zsh <($out/bin/swayward completions zsh)

    install -Dm755 contrib/sway-to-kdl $out/bin/swayward-sway-to-kdl
    install -Dm644 resources/swayward.desktop -t $out/share/wayland-sessions
    install -Dm644 resources/swayward-portals.conf -t $out/share/xdg-desktop-portal
  ''
  + lib.optionalString withSystemd ''
    install -Dm755 resources/swayward-session $out/bin/swayward-session
    install -Dm644 resources/swayward{.service,-shutdown.target} -t $out/lib/systemd/user
  '';

  env = {
    RUSTFLAGS = toString (
      map (arg: "-C link-arg=" + arg) [
        "-Wl,--push-state,--no-as-needed"
        "-lEGL"
        "-lwayland-client"
        "-Wl,--pop-state"
      ]
    );
    SWAYWARD_BUILD_COMMIT = "swayward-v${finalAttrs.version}";
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-V";
  doInstallCheck = true;

  passthru = {
    providedSessions = [ "swayward" ];
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "swayward-v(.*)"
      ];
    };
  };

  meta = {
    description = "i3/sway-compatible Wayland compositor based on niri";
    homepage = "https://github.com/swayward-wm/swayward";
    changelog = "https://github.com/swayward-wm/swayward/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      gpl3Plus
      mit
    ];
    maintainers = with lib.maintainers; [ martintrojer ];
    mainProgram = "swayward";
    platforms = lib.platforms.linux;
  };
})
