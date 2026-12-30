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
  procps,
  sqlite,
  vulkan-loader,
  wayland,
  writableTmpDirAsHomeHook,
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
  version = "0.13.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "danieldaeschle";
    repo = "rusty-teams";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UyJcLbodZUA7tfzrqE9F5DU8qmcSn7+kkm5nDYHL7fQ=";
  };

  cargoHash = "sha256-KkF8sMtN4BR+qEXuQbw3eoa9yIX3ysSyhHKC7hzCEqo=";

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

  # sign_out tests run `ps` and write to $HOME
  nativeCheckInputs = [
    procps
    writableTmpDirAsHomeHook
  ];

  cargoBuildFlags = [
    "-p"
    "app"
  ];

  env =
    let
      ccTarget = builtins.replaceStrings [ "-" ] [ "_" ] clangStdenv.hostPlatform.rust.rustcTarget;
    in
    {
      # Upstream sets `incremental = true` for release, but Nix discards the cache after each build
      CARGO_INCREMENTAL = "0";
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
    "--skip=layout_guard::frames::"
    "--skip=views::chat_list_menu_tests::"
    "--skip=views::manage_team_requests::tests::one_person_is_accepted_and_the_rest_denied"
    "--skip=views::manage_team_tags_tests::"
    "--skip=views::message_context_menu_tests::"
    "--skip=views::popup_tooltip_tests::"
    "--skip=views::shortcuts_dialog::tests::a_recorded_combination_is_saved_and_does_not_run_while_recording"
    "--skip=views::shortcuts_dialog::tests::the_dialog_card_has_room_for_the_shortcut_rows"
    "--skip=views::workflows_dialog_tests::workflows_show_the_templates_and_the_search_narrows_them"
    # Flaky in release builds: the tests do not wait for the splash screen to go away
    "--skip=_speech_tests::"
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
