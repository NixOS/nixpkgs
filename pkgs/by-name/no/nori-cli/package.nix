{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook3,
  alsa-lib,
  dbus,
  glib,
  glib-networking,
  gtk3,
  libpulseaudio,
  libsoup_3,
  libx11,
  sqlite,
  webkitgtk_4_1,
  xdg-utils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;
  pname = "nori-cli";
  version = "1.3.5";

  src = fetchFromGitHub {
    owner = "norifm";
    repo = "nori";
    rev = "v${finalAttrs.version}";
    hash = "sha256-1Qyk6d/5Ty4Dbx/kFbUcY+x6nC4ZKmeVz6uUK7PFI/g=";
  };

  cargoHash = "sha256-2LelbqpBAwLy9ZLURrrHgS6lBrQuY+fgmAGfd5vR6cc=";

  cargoBuildFlags = [
    "--package"
    "nori-cli"
  ];

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    sqlite
    alsa-lib
    dbus
    glib
    glib-networking
    gtk3
    libsoup_3
    libx11
    webkitgtk_4_1
  ];

  env = {
    # Upstream's .cargo/config.toml sets rustc-wrapper = "sccache", which is not available in the build sandbox.
    RUSTC_WRAPPER = "";
    # Nix builds are one-shot, so incremental compilation artifacts are not reused.
    CARGO_INCREMENTAL = "0";
  };

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libpulseaudio ]}
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]}
    )
  '';

  # Some upstream workspace tests build a plugin fixture for wasm32-wasip2, which
  # nixpkgs' rustc does not target. Run this package's tests without those fixtures.
  cargoTestFlags = [
    "--package"
    "nori-cli"
  ];
  checkFlags = [
    "--skip"
    "a_plugin_says_what_it_is_before_it_is_installed"
    "--skip"
    "a_plugins_action_ends_a_songs_menu"
    "--skip"
    "a_plugins_lines_show_in_the_player"
    "--skip"
    "the_kind_chosen_reaches_its_form"
    "--skip"
    "nothing_to_ask_adds_at_once"
    "--skip"
    "the_account_pages_keys_say_how_it_goes_on"
    "--skip"
    "the_first_screen_lists_offers_quietly"
    "--skip"
    "a_repo_failing_leaves_the_kinds"
    "--skip"
    "choosing_an_offer_installs_or_turns_it_on"
    "--skip"
    "the_welcome_picks_where_the_music_is"
    "--skip"
    "one_source_picked_signs_in_on_its_form"
    "--skip"
    "several_sources_sign_in_from_a_list"
  ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    output="$("$out/bin/nori-cli" --help 2>&1 || true)"
    grep -q "usage: nori-cli" <<< "$output"
    runHook postInstallCheck
  '';

  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/nori-cli/LICENSE"
  '';

  meta = {
    description = "Terminal music player for Navidrome, Subsonic, YouTube Music, SoundCloud and local files";
    homepage = "https://norifm.com";
    changelog = "https://github.com/norifm/nori/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      juanqp07
      toasteruwu
    ];
    mainProgram = "nori-cli";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
})
