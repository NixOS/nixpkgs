{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  coreutils,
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
  nix-update-script,
  noto-fonts,
  openssh,
  pkg-config,
  sqlite,
  steam-run-free,
  vulkan-loader,
  wayland,
  writeText,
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

  testFontconfig = writeText "rimstack-test-fonts.conf" ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <dir>${noto-fonts}</dir>
      <cachedir prefix="xdg">fontconfig</cachedir>
      <alias>
        <family>sans-serif</family>
        <prefer><family>Noto Sans</family></prefer>
      </alias>
      <alias>
        <family>monospace</family>
        <prefer><family>Noto Sans Mono</family></prefer>
      </alias>
    </fontconfig>
  '';
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rimstack";
  version = "1.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TheForgotten69";
    repo = "RimStack";
    tag = "v${finalAttrs.version}";
    hash = "sha256-48/kw3Nh0+Jb3wYjgp9xW9ai0XtE1Uzf/Ft1xtc3b2w=";
  };

  cargoHash = "sha256-gXXenNCWsM9wtIWrGp3uKZA6og5/UxaBo8yXJXCWFKc=";

  patches = [
    ./disable-desktop-install.patch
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
      substituteInPlace crates/app/src/workspace/load_order/tests/together.rs \
        --replace-fail $'#[cfg(unix)]\n#[test]\nfn mods_activated_together' \
                       $'#[cfg(target_os = "linux")]\n#[test]\nfn mods_activated_together'

      # On macOS these shortcuts use Command.
      substituteInPlace crates/app/src/ui/mods/tests.rs \
        --replace-fail 'simulate_keystrokes("ctrl-f")' 'simulate_keystrokes("cmd-f")'
      substituteInPlace crates/app/src/ui/widget_tests.rs \
        --replace-fail 'simulate_keystrokes("up up ctrl-z")' 'simulate_keystrokes("up up cmd-z")' \
        --replace-fail 'simulate_keystrokes("ctrl-a ctrl-c backspace")' 'simulate_keystrokes("cmd-a cmd-c backspace")'
    '';

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    sqlite
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    fontconfig
    freetype
    libxcb
    libxkbcommon
  ];

  # Override rusqlite's bundled feature to link against Nixpkgs' SQLite.
  env.LIBSQLITE3_SYS_USE_PKG_CONFIG = true;

  # The Nix Darwin SDK does not include the Metal shader compiler.
  buildFeatures = lib.optionals stdenv.hostPlatform.isDarwin [ "gpui_platform/runtime_shaders" ];

  # The HTTP cache test starts a server on loopback.
  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    gitForMods
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ (lib.getBin fontconfig) ];

  preCheck = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchShebangs --build tools/fixture-game.sh tools/fixture-downloads.sh
    # Upstream's Linux CI uses Noto for the layout tests.
    export FONTCONFIG_FILE="${testFontconfig}"
  '';

  checkFlags =
    lib.optionals stdenv.hostPlatform.isLinux [
      # This process-detection test passes outside the Nix build sandbox.
      "--skip=workspace::load_order::tests::nothing_is_saved_while_the_game_runs"
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      # These tests initialize AppKit on a Cargo test thread.
      "--skip=jobs::tests::a_wait_starts_again_when_the_lane_is_asked_again"
      "--skip=jobs::tests::an_answer_asked_again_meanwhile_is_dropped"
      "--skip=jobs::tests::quiet_waits_asked_in_a_burst_end_once_after_the_last"
      "--skip=ui::counts::tests::a_change_draws_again_the_views_that_read_the_counts_alone"
      "--skip=ui::fork_tests::"
      "--skip=ui::layout_checks::the_hint_is_let_go_on_a_press_a_key_or_the_wheel"
      "--skip=ui::layout_checks::the_mods_tab_fits_the_first_window_at_every_text_size"
      "--skip=ui::layout_checks::the_mods_tab_fits_the_smallest_window_at_every_text_size"
      "--skip=ui::layout_checks::the_status_bar_tells_the_first_line_of_the_tip_pointed_at"
      "--skip=ui::settings::tests::a_choice_of_many_ends_before_the_way_back_to_its_default"
      "--skip=ui::settings::tests::every_part_of_settings_fits_at_every_text_size"
      "--skip=ui::thumbs::tests::rows_ahead_wait_behind_the_rows_in_view_and_gain_a_view_once_shown"
      "--skip=ui::widget_tests::a_view_that_asks_while_it_is_drawn_is_drawn_again_after"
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
