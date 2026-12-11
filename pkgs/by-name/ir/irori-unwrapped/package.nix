{
  lib,
  stdenv,
  fetchFromGitHub,
  aria2,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  aurelia,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  aurelia,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  llvmPackages,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  llvmPackages,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ludusavi,
  makeBinaryWrapper,
  nix-update-script,
  p7zip,
  pciutils,
  perl,
  pkg-config,
  procps,
  pulseaudio,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  python3,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  python3,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.6.0";
=======
<<<<<<< HEAD
  version = "1.6.0";
=======
  version = "1.6.5";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.6.5";
=======
  version = "1.6.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "irori-app";
    repo = "irori";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-i2DNwg7CjmHlh1pfRBxrsRGw32Krsbl+dIM1CksWIx0=";
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ]
  ++ lib.optionals withWebLogin [ wrapGAppsHook3 ];

  buildInputs = [
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-i2DNwg7CjmHlh1pfRBxrsRGw32Krsbl+dIM1CksWIx0=";
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ]
  ++ lib.optionals withWebLogin [ wrapGAppsHook3 ];

  buildInputs = [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fontconfig
    freetype
    libxcb
    libxkbcommon
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    sqlite
    udev
    zstd
  ]
  ++ lib.optionals withWebLogin [
<<<<<<< HEAD
=======
=======
    udev
  ]
  ++ lib.optionals (withWebLogin && stdenv.hostPlatform.isLinux) [
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    udev
  ]
  ++ lib.optionals (withWebLogin && stdenv.hostPlatform.isLinux) [
=======
    sqlite
    udev
    zstd
  ]
  ++ lib.optionals withWebLogin [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    glib-networking
    gtk3
    webkitgtk_4_1
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-bO6hULHI1tu8QJAuFRqn/7ie0S0/5vYwhCSvV1byC3c=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-bO6hULHI1tu8QJAuFRqn/7ie0S0/5vYwhCSvV1byC3c=";
=======
  cargoHash = "sha256-TWZwo3cxGHxm1/Fo0/UYWV8VJ6w9UDmqllElyVtcKWo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-TWZwo3cxGHxm1/Fo0/UYWV8VJ6w9UDmqllElyVtcKWo=";
=======
  cargoHash = "sha256-bO6hULHI1tu8QJAuFRqn/7ie0S0/5vYwhCSvV1byC3c=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  env = {
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    CARGO_PROFILE_RELEASE_LTO = "thin";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  }
  // lib.optionalAttrs stdenv.hostPlatform.isLinux {
    RUSTFLAGS = "-C link-arg=-fuse-ld=lld -C link-arg=-Wl,--icf=safe -C link-arg=-Wl,-z,pack-relative-relocs";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  }
  // lib.optionalAttrs stdenv.hostPlatform.isLinux {
    RUSTFLAGS = "-C link-arg=-fuse-ld=lld -C link-arg=-Wl,--icf=safe -C link-arg=-Wl,-z,pack-relative-relocs";
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeCheckInputs = [
    cacert
    perl
    procps
    writableTmpDirAsHomeHook
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  # Most gpui tests abort in the darwin sandbox: AppKit can't load its appearance there
  doCheck = !stdenv.hostPlatform.isDarwin;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # Most gpui tests abort in the darwin sandbox: AppKit can't load its appearance there
  doCheck = !stdenv.hostPlatform.isDarwin;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  checkFlags = [
    "--skip=allocator::tests::linux_mimalloc_disables_thp_without_prctl_thp_disable"
    "--skip=sync::tests::syncs_with_another_device_through_a_folder"
    "--skip=aurelia::tests::cli_wrapper_parses_all_json_commands_and_streams_progress"
    "--skip=aurelia::tests::steam_store_ops_and_automatic_vac_fallback_end_to_end"
    "--skip=workshop::tests::workshop_adapter_roundtrips_browse_status_subscribe_and_unsubscribe"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  postInstall = ''
    install -Dm644 packaging/irori.desktop -t $out/share/applications
    install -Dm644 packaging/irori.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 packaging/irori-symbolic.svg -t $out/share/icons/hicolor/symbolic/apps
    install -Dm644 packaging/linux/app.irori.Irori.metainfo.xml -t $out/share/metainfo
  '';
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  ];

  postInstall = ''
    install -Dm644 packaging/irori.desktop -t $out/share/applications
    install -Dm644 packaging/irori.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 packaging/irori-symbolic.svg -t $out/share/icons/hicolor/symbolic/apps
    install -Dm644 packaging/linux/app.irori.Irori.metainfo.xml -t $out/share/metainfo
  '';
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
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
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cargoTestFlags = [ "--workspace" ] ++ lib.optionals (!withWebLogin) [ "--exclude=irori-sign-in" ];

  checkType = "ci";
  dontUseCargoParallelTests = true;
  dontWrapGApps = true;

<<<<<<< HEAD
<<<<<<< HEAD
  passthru.updateScript = nix-update-script { };
=======
<<<<<<< HEAD
<<<<<<< HEAD
  passthru.updateScript = nix-update-script { };
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  passthru = {
    providedSessions = [ "irori-session" ];
    updateScript = nix-update-script { };
  };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  passthru.updateScript = nix-update-script { };
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
=======
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    maintainers = with lib.maintainers; [
      iedame
      keenanweaver
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mainProgram = "irori";
  };
})
