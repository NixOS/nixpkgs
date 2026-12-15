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
  llvmPackages,
  ludusavi,
  makeBinaryWrapper,
  nix-update-script,
  p7zip,
  pciutils,
  perl,
  pkg-config,
  procps,
  pulseaudio,
  python3,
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
  version = "1.6.5";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "irori-app";
    repo = "irori";
    tag = "v${finalAttrs.version}";
    hash = "sha256-W/l3E7ccP+wu7z8Dqo29ZOBHJNAhmR02gImLrLWc6tw=";
  };

  nativeBuildInputs = [
    llvmPackages.bintools
    makeBinaryWrapper
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ python3 ]
  ++ lib.optionals (withWebLogin && stdenv.hostPlatform.isLinux) [ wrapGAppsHook3 ];

  buildInputs = [
    sqlite
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    fontconfig
    freetype
    libxcb
    libxkbcommon
    udev
  ]
  ++ lib.optionals (withWebLogin && stdenv.hostPlatform.isLinux) [
    glib-networking
    gtk3
    webkitgtk_4_1
  ];

  cargoHash = "sha256-TWZwo3cxGHxm1/Fo0/UYWV8VJ6w9UDmqllElyVtcKWo=";

  env = {
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    CARGO_PROFILE_RELEASE_LTO = "thin";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isLinux {
    RUSTFLAGS = "-C link-arg=-fuse-ld=lld -C link-arg=-Wl,--icf=safe -C link-arg=-Wl,-z,pack-relative-relocs";
  };

  nativeCheckInputs = [
    cacert
    perl
    procps
    writableTmpDirAsHomeHook
  ];

  # Most gpui tests abort in the darwin sandbox: AppKit can't load its appearance there
  doCheck = !stdenv.hostPlatform.isDarwin;

  checkFlags = [
    "--skip=allocator::tests::linux_mimalloc_disables_thp_without_prctl_thp_disable"
    "--skip=sync::tests::syncs_with_another_device_through_a_folder"
    "--skip=aurelia::tests::cli_wrapper_parses_all_json_commands_and_streams_progress"
    "--skip=aurelia::tests::steam_store_ops_and_automatic_vac_fallback_end_to_end"
    "--skip=workshop::tests::workshop_adapter_roundtrips_browse_status_subscribe_and_unsubscribe"
    "--skip=install::update::tests::streaming_update_space_uses_largest_staged_file_not_sum_of_replacements"
    "--skip=palette::tests::ui::finds_games_by_search_and_follows_the_running_ones"
  ];

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm644 packaging/irori.desktop -t $out/share/applications
      install -Dm644 packaging/session/irori-session.desktop -t $out/share/wayland-sessions
      substituteInPlace $out/share/wayland-sessions/irori-session.desktop \
        --replace-fail "Exec=irori-session" "Exec=$out/bin/irori-session"
      install -Dm644 packaging/irori.svg -t $out/share/icons/hicolor/scalable/apps
      install -Dm644 packaging/irori-symbolic.svg -t $out/share/icons/hicolor/symbolic/apps
      install -Dm644 packaging/linux/app.irori.Irori.metainfo.xml -t $out/share/metainfo
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      app=$out/Applications/Irori.app
      mkdir -p $app/Contents/{MacOS,Resources}
      mv $out/bin/* $app/Contents/MacOS
      install -Dm644 packaging/irori.icns -t $app/Contents/Resources
      # Upstream's Info.plist: the irori:// scheme and the folder access prompts
      python3 -c '
      import plistlib, sys
      sys.path.insert(0, "packaging")
      from package import macos_info
      info = macos_info(sys.argv[1])
      info["CFBundleIconFile"] = "irori.icns"
      plistlib.dump(info, open(sys.argv[2], "wb"))
      ' ${finalAttrs.version} $app/Contents/Info.plist
      makeWrapper $app/Contents/MacOS/irori $out/bin/irori
    '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  postFixup =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf --add-rpath ${
        lib.makeLibraryPath [
          libGL
          vulkan-loader
          wayland
        ]
      } $out/bin/irori
    ''
    + ''
      wrapProgram ${
        if stdenv.hostPlatform.isDarwin then "$out/Applications/Irori.app/Contents/MacOS" else "$out/bin"
      }/irori \
        --prefix PATH : ${
          lib.makeBinPath (
            [
              aria2 # BitTorrent downloads
              aurelia # Steam installs and Workshop, opt-in
              cabextract # winetricks
              curl # winetricks
              ffmpeg # videos
              innoextract # GOG Windows offline installers
              libarchive # .rar mods
              ludusavi # save backups
              p7zip # winetricks
              unzip # GOG Linux offline installers, winetricks
              yt-dlp # trailers
            ]
            ++ lib.optionals stdenv.hostPlatform.isLinux [
              bubblewrap # per-game sandbox
              desktop-file-utils # shortcuts
              fuse-overlayfs # mod overlays
              grim # screenshots
              pciutils # system info
              pulseaudio # volume controls (pactl)
              vulkan-tools # system info
              xdg-utils # opening links, irori:// and nxm:// handlers
              zenity # winetricks
            ]
            ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86_64) [
              umu-launcher # Proton games
            ]
          )
        }
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      wrapProgram $out/bin/irori-session --set-default IRORI_BIN $out/bin/irori
      ${lib.optionalString withWebLogin "wrapGApp $out/bin/irori-sign-in"}
    '';

  cargoBuildFlags = [
    "--package=irori"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ "--package=irori-session" ]
  ++ lib.optionals withWebLogin [ "--package=irori-sign-in" ];

  cargoTestFlags = [ "--workspace" ] ++ lib.optionals (!withWebLogin) [ "--exclude=irori-sign-in" ];

  checkType = "ci";
  dontUseCargoParallelTests = true;
  dontWrapGApps = true;

  passthru = {
    providedSessions = [ "irori-session" ];
    updateScript = nix-update-script { };
  };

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
    maintainers = with lib.maintainers; [
      iedame
      keenanweaver
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "irori";
  };
})
