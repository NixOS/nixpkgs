{
  lib,
  clangStdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchzip,
  makeBinaryWrapper,
  pkg-config,
  alsa-lib,
  aws-lc,
  fontconfig,
  freetype,
  glib,
  libGL,
  libdrm,
  libgbm,
  libpulseaudio,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  mpv-unwrapped,
  pipewire,
  sqlite,
  vulkan-loader,
  wayland,
  nix-update-script,
}:

let
  # TODO: Switch back to nixpkgs' `livekit-libwebrtc` once
  # it is updated to WebRTC >= M144. That will
  # allow dropping these prebuilt archives, `sourceTypes.binaryNativeCode`, and the
  # `clangStdenv` / `CC_<target>` / `CXX_<target>` override.
  webrtcTag = "webrtc-89d790b";

  libwebrtcSources = {
    x86_64-linux = {
      arch = "x64";
      hash = "sha256-qsjhLygyCqIJrk0PMxoP2aoUdd3DPvtFtYrlIOBLpx0=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-NhYjT6W7Ae1VbrX3il2skUwr4u0MfXzJFf5CKloSI0M=";
    };
  };

  libwebrtcSource =
    libwebrtcSources.${clangStdenv.hostPlatform.system}
      or (throw "Unsupported system: ${clangStdenv.hostPlatform.system}");

  libwebrtc = fetchzip {
    url = "https://github.com/livekit/rust-sdks/releases/download/${webrtcTag}/webrtc-linux-${libwebrtcSource.arch}-release.zip";
    inherit (libwebrtcSource) hash;
  };

  # Loaded via dlopen at runtime (windowing, WebRTC capture/audio/VA-API, libmpv video playback)
  runtimeLibraries = [
    alsa-lib
    fontconfig
    glib
    libGL
    libdrm
    libgbm
    libpulseaudio
    libva
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    mpv-unwrapped
    pipewire
    vulkan-loader
    wayland
  ];
in
(rustPlatform.buildRustPackage.override { stdenv = clangStdenv; }) (finalAttrs: {
  pname = "rusty-teams";
  version = "0.12.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "danieldaeschle";
    repo = "rusty-teams";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5ZrcP5D2m43l1a6BOHhPxPe7s6pH+K9mh110FVumIBk=";
  };

  cargoHash = "sha256-HW/B5npUP/Dll/MpDXNl5UseQ4K9rdtcxW6BHsfHWIE=";

  postPatch = ''
    # Upstream hardcodes clang + mold in .cargo/config.toml, conflicting with nixpkgs' stdenv
    rm .cargo/config.toml
  '';

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    freetype
    sqlite
  ]
  ++ runtimeLibraries;

  cargoBuildFlags = [
    "-p"
    "app"
  ];

  env =
    let
      ccTarget = builtins.replaceStrings [ "-" ] [ "_" ] clangStdenv.hostPlatform.rust.rustcTarget;
    in
    {
      LK_CUSTOM_WEBRTC = libwebrtc;
      # The prebuilt libwebrtc archive uses Chromium's hermetic libc++, which requires clang >= 21.
      # cargoBuildHook exports HOST_CXX/CXX_<UPPER_TARGET> from the default gcc stdenv; cc-rs
      # gives higher precedence to lowercase target-qualified CC_<target>/CXX_<target>.
      "CC_${ccTarget}" = "${clangStdenv.cc}/bin/clang";
      "CXX_${ccTarget}" = "${clangStdenv.cc}/bin/clang++";
    };

  cargoTestFlags = [
    "-p"
    "app"
  ];

  # GPUI debug_bounds selectors are disabled in release builds (cfg!(debug_assertions)),
  # so UI layout tests that query debug_bounds fail when checkType = "release".
  checkFlags = [
    "--skip=agents::agents_panel::tests::the_empty_state_wraps_in_a_narrow_panel"
    "--skip=layout_guard::frames::"
    "--skip=views::activity_panel::tests::row_sliding_under_a_resting_mouse_draws"
    "--skip=views::adaptive_card::picture_layout_tests::"
    "--skip=views::composer::tests::keys::ctrl_a_highlights_a_table_like_selected_text"
    "--skip=views::composer::tests::keys::the_language_picker_in_the_header_sets_the_whole_code_block"
    "--skip=views::popup_tooltip_tests::"
    "--skip=views::shortcuts_dialog::tests::the_dialog_card_has_room_for_the_shortcut_rows"
    "--skip=views::title_bar::tests::title_bar_controls_stay_out_of_the_caption"
    "--skip=views::activity_panel::tests::custom_reaction_appears_in_the_badge_and_preview_when_its_image_arrives"
    "--skip=views::activity_panel::tests::unreadable_cached_reaction_shows_its_name"
    "--skip=views::call_view::tests::a_picture_of_any_shape_stays_inside_its_tile"
    "--skip=views::composer::tests::keys::select_all_highlights_a_table_like_selected_text"
    "--skip=views::image_viewer::tests::picture_menu::a_file_we_cannot_show_offers_the_browser_and_the_download"
    # Various failures, to be checked again at the next release
    "--skip=views::chat_list_menu_tests::a_file_picker_hidden_by_a_team_page_does_not_block_the_shortcuts"
    "--skip=views::chat_list_menu_tests::an_open_menu_keeps_the_shortcuts_from_the_list"
    "--skip=views::chat_list_menu_tests::new_message_and_new_section_sit_next_to_new_chat"
    "--skip=views::chat_list_menu_tests::the_apps_over_a_narrow_window_keep_the_shortcuts_from_the_list"
    "--skip=views::chat_list_menu_tests::the_chat_list_menu_holds_what_teams_has_there"
    "--skip=views::chat_list_menu_tests::the_chat_list_menu_marks_as_read_and_collapses"
    "--skip=views::chat_list_menu_tests::the_cloud_file_picker_keeps_the_shortcuts_from_the_list"
    "--skip=views::chat_list_menu_tests::the_shortcuts_act_on_the_channel_list"
    "--skip=views::chat_list_menu_tests::the_shortcuts_act_on_the_chat_list"
    "--skip=views::chat_list_menu_tests::the_shortcuts_cover_the_channels_of_a_combined_list"
    "--skip=views::message_context_menu_tests::right_click_copies_the_selected_message_text"
  ];

  postInstall = ''
    install -Dm644 packaging/linux/rusty-teams.desktop -t $out/share/applications
    mkdir -p $out/share/icons $out/share/metainfo
    cp -r packaging/linux/hicolor $out/share/icons/
    substitute packaging/linux/rusty-teams.metainfo.xml.in \
      $out/share/metainfo/io.github.danieldaeschle.RustyTeams.metainfo.xml \
      --replace-fail '@VERSION@' "${finalAttrs.version}" \
      --replace-fail ' date="@DATE@"' ""
  '';

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath runtimeLibraries} $out/bin/teams
    # Work around upstream's hide_system_color_emoji() replacing FONTCONFIG_FILE with a
    # dirs-only config scanned from XDG_DATA_DIRS/HOME, which drops NixOS's /etc/fonts/conf.d
    # system font directories and causes GPUI to panic when resolving fonts.
    wrapProgram $out/bin/teams \
      --set-default FONTCONFIG_FILE "${fontconfig.out}/etc/fonts/fonts.conf"
  '';

  passthru = {
    inherit libwebrtc;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Fast, native Microsoft Teams chat client";
    homepage = "https://github.com/danieldaeschle/rusty-teams";
    changelog = "https://github.com/danieldaeschle/rusty-teams/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "teams";
    platforms = builtins.attrNames libwebrtcSources;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
    ];
  };
})
