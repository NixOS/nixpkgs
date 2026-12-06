{
  lib,
  stdenv,
  fetchFromGitHub,
  aria2,
  bubblewrap,
  cabextract,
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
  version = "1.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "irori-app";
    repo = "irori";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qF/UEF8fWWn3VsfYwM1jvsCbq5WHvqXng6wT/loPmRo=";
  };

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

  cargoHash = "sha256-JyQsjijLPBiXzw81E6vO+CjjMrqayX/sGTf5ArBI2Gg=";

  nativeCheckInputs = [
    perl
    procps
    writableTmpDirAsHomeHook
  ];

  checkFlags = [
    "--skip=sync::tests::syncs_with_another_device_through_a_folder"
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
