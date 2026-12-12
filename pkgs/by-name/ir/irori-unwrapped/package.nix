{
  lib,
  stdenv,
  fetchFromGitHub,
  aria2,
  aurelia,
  bubblewrap,
  cabextract,
  cacert,
  curl,
  desktop-file-utils,
  fetchpatch2,
  ffmpeg,
  fontconfig,
  freetype,
  fuse-overlayfs,
  glib-networking,
  grim,
  gtk3,
  innoextract,
  libGL,
  libarchive,
  libxcb,
  libxkbcommon,
  ludusavi,
  makeBinaryWrapper,
  nix-update-script,
  p7zip,
  pciutils,
  perl,
  pkg-config,
  procps,
  pulseaudio,
  rustPlatform,
  sqlite,
  udev,
  umu-launcher,
  unzip,
  versionCheckHook,
  vulkan-loader,
  vulkan-tools,
  wayland,
  webkitgtk_4_1,
  wrapGAppsHook3,
  writableTmpDirAsHomeHook,
  xdg-utils,
  yt-dlp,
  zenity,
  zstd,
  withWebLogin ? true, # If false, Xbox login does not work
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "irori-unwrapped";
  version = "1.6.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "irori-app";
    repo = "irori";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i2DNwg7CjmHlh1pfRBxrsRGw32Krsbl+dIM1CksWIx0=";
  };

  patches = [
    # fixes launching during setup, remove on next release
    (fetchpatch2 {
      url = "https://github.com/irori-app/irori/commit/91209bebb214b729ebe9388902271f847336e420.patch?full_index=1";
      hash = "sha256-ZAKlVTdq5BbhwHlM02X6ekAeaq6G/IIdc1Z7GssiSOU=";
      name = "fix-launch-during-prepare.patch";
    })
  ];

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ]
  ++ lib.optionals withWebLogin [ wrapGAppsHook3 ];

  buildInputs = [
    fontconfig
    freetype
    libxcb
    libxkbcommon
    sqlite
    udev
    zstd
  ]
  ++ lib.optionals withWebLogin [
    glib-networking
    gtk3
    webkitgtk_4_1
  ];

  cargoHash = "sha256-bO6hULHI1tu8QJAuFRqn/7ie0S0/5vYwhCSvV1byC3c=";

  env = {
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    CARGO_PROFILE_RELEASE_LTO = "thin";
  };

  nativeCheckInputs = [
    cacert
    perl
    procps
    writableTmpDirAsHomeHook
  ];

  checkFlags = [
    "--skip=allocator::tests::linux_mimalloc_disables_thp_without_prctl_thp_disable"
    "--skip=sync::tests::syncs_with_another_device_through_a_folder"
    "--skip=aurelia::tests::cli_wrapper_parses_all_json_commands_and_streams_progress"
    "--skip=aurelia::tests::steam_store_ops_and_automatic_vac_fallback_end_to_end"
    "--skip=workshop::tests::workshop_adapter_roundtrips_browse_status_subscribe_and_unsubscribe"
    "--skip=install::update::tests::streaming_update_space_uses_largest_staged_file_not_sum_of_replacements"
    "--skip=palette::tests::ui::finds_games_by_search_and_follows_the_running_ones"
  ];

  postInstall = ''
    install -Dm644 packaging/irori.desktop -t $out/share/applications
    install -Dm644 packaging/irori.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 packaging/irori-symbolic.svg -t $out/share/icons/hicolor/symbolic/apps
    install -Dm644 packaging/linux/app.irori.Irori.metainfo.xml -t $out/share/metainfo
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    } $out/bin/irori
    wrapProgram $out/bin/irori \
      --prefix PATH : ${
        lib.makeBinPath (
          [
            aria2 # BitTorrent downloads
            aurelia # Steam installs and Workshop, opt-in
            bubblewrap # per-game sandbox
            cabextract # winetricks
            curl # winetricks
            desktop-file-utils # shortcuts
            ffmpeg # videos
            fuse-overlayfs # mod overlays
            grim # screenshots
            innoextract # GOG Windows offline installers
            libarchive # .rar mods
            ludusavi # save backups
            p7zip # winetricks
            pciutils # system info
            pulseaudio # volume controls (pactl)
          ]
          ++ lib.optionals stdenv.hostPlatform.isx86_64 [
            umu-launcher # Proton games
          ]
          ++ [
            unzip # GOG Linux offline installers, winetricks
            vulkan-tools # system info
            xdg-utils # opening links, irori:// and nxm:// handlers
            yt-dlp # trailers
            zenity # winetricks
          ]
        )
      }
    ${lib.optionalString withWebLogin "wrapGApp $out/bin/irori-sign-in"}
  '';

  cargoBuildFlags = [ "--package=irori" ] ++ lib.optionals withWebLogin [ "--package=irori-sign-in" ];
  cargoTestFlags = [ "--workspace" ] ++ lib.optionals (!withWebLogin) [ "--exclude=irori-sign-in" ];

  checkType = "ci";
  dontUseCargoParallelTests = true;
  dontWrapGApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Native game launcher for Epic, GOG, Amazon, itch.io, Steam and emulators";
    longDescription = ''
      On x86_64-linux, use the `irori` package, which runs Irori inside the Steam runtime.
      On aarch64-linux, use `irori-unwrapped`. Irori downloads arm64 Proton builds with FEX
      built in, so Windows games need no extra setup. x86 programs need an x86 emulator
      registered through binfmt_misc, such as `boot.binfmt.emulatedSystems = [ "x86_64-linux" ];`
      for qemu-user, or FEX or Box64 via `boot.binfmt.registrations`.
    '';
    homepage = "https://irori.app";
    changelog = "https://github.com/irori-app/irori/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
    mainProgram = "irori";
  };
})
