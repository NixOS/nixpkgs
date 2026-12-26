{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "spaceman";
  version = "0.3.8";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "anomalyco";
    repo = "spaceman";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9PZHMMXd+AxHf02Yi5iEaqg+5QkG58z3i/T1CbiZDDQ=";
  };

  cargoHash = "sha256-mB/L+gmFINE9xxnlSBc3PBb/xC/Ee9WX87RVKTZyDrg=";

  # The app executable is spaceman-agent, from the agent/ workspace member.
  # upstream pins rust-version = "1.100" but it builds and passes
  # on 1.99; drop --ignore-rust-version once the default rustc is 1.100.
  cargoBuildFlags = [
    "--workspace"
    "--ignore-rust-version"
  ];
  cargoTestFlags = [ "--ignore-rust-version" ];

  # rune-text include_bytes!s its fonts from ../rune/assets in the rune repo,
  # a sibling crate that vendoring renames to rune-<version>.
  postPatch = ''
    ln -s rune-0.0.1 "$NIX_BUILD_TOP/$(stripHash "$cargoDeps")/source-git-0/rune"
  '';

  checkFlags = [
    # Wall-clock deadline on a run-loop wake; misses it on a loaded builder.
    "--skip=macos::tests::window_event_monitor_wakes_parked_run_loop_on_refresh_and_drop"
    # The sandbox blocks /usr/bin/{true,codesign,csreq} and /bin/{sleep,cat}.
    "--skip=updater::bundle::tests::a_zip_must_hold_exactly_spaceman_app"
    "--skip=updater::bundle::tests::only_anomalys_signature_team_and_identity_pass"
    "--skip=updater::bundle::tests::the_developer_id_requirement_compiles_and_names_the_team"
    "--skip=input_supervisor::symbolic_guard::tests::a_killed_pipe_holder_wakes_the_watchdog_at_once"
    "--skip=input_supervisor::symbolic_guard::tests::a_watchdog_that_never_gets_ready_never_takes_command_tab"
    # Needs a selected keyboard input source, which a headless builder lacks.
    "--skip=keyboard_layout::tests::current_dvorak_resolves_logical_hotkey_characters"
  ];

  # no icon, upstream compiles app/AppIcon.icon with Xcode's actool,
  # which the sandbox lacks.
  postInstall = ''
    app=$out/Applications/Spaceman.app/Contents
    mkdir -p $app/MacOS
    cp app/Info.plist $app/Info.plist
    mv $out/bin/spaceman-agent $app/MacOS/
    mv $out/bin/spaceman $app/MacOS/
    ln -s $app/MacOS/spaceman $out/bin/spaceman
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "macOS tiling window manager with stable logical windows";
    homepage = "https://anoma.ly/spaceman";
    changelog = "https://github.com/anomalyco/spaceman/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ arunoruto ];
    platforms = lib.platforms.darwin;
    mainProgram = "spaceman";
    mainDarwinApp = "Spaceman.app";
  };
})
