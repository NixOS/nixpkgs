{
  lib,
  stdenv,
  fetchFromGitHub,
  bzip2,
  cargo-tauri,
  cmake,
  dbus,
  fetchPnpmDeps,
  flatpak,
  glib-networking,
  libayatana-appindicator,
  nix-update-script,
  nodejs,
  pkg-config,
  pnpmConfigHook,
  pnpm_12,
  rustPlatform,
  webkitgtk_4_1,
  wrapGAppsHook3,
  withFlatpak ? stdenv.hostPlatform.isLinux,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "quiver-launcher-unwrapped";
  version = "4.4.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "QuiverLauncher";
    repo = "quiver-launcher";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pzuk23c6FndHRlMlL9DGN32BX+sRihIAgibn4XlWidA=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    cmake
    nodejs
    pkg-config
    pnpmConfigHook
    pnpm_12
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ];

  buildInputs = [
    bzip2
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    dbus
    glib-networking
    libayatana-appindicator
    webkitgtk_4_1
  ];

  cargoHash = "sha256-D8tv/oBQ5gBB7Ao6ZJzy6MFhgNXf/37H1lmeON/OXdo=";

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=install::tests::installs_the_app_in_a_real_disk_image"
    "--skip=port_prepare::tests::picks_a_program_for_this_system_and_finds_a_renamed_appimage"
    "--skip=update::tests::checks_a_mac_apps_signature"
  ];

  postCheck = ''
    NODE_OPTIONS=--no-experimental-webstorage pnpm test
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    rm -r $out/share/applications $out/share/icons
    install -Dm644 apps/launcher/flatpak/com.quiverlauncher.QuiverLauncher.desktop -t $out/share/applications
    install -Dm644 apps/launcher/flatpak/com.quiverlauncher.QuiverLauncher.metainfo.xml -t $out/share/metainfo
    install -Dm644 apps/launcher/src-tauri/icons/32x32.png $out/share/icons/hicolor/32x32/apps/com.quiverlauncher.QuiverLauncher.png
    install -Dm644 apps/launcher/src-tauri/icons/128x128.png $out/share/icons/hicolor/128x128/apps/com.quiverlauncher.QuiverLauncher.png
    install -Dm644 apps/launcher/src-tauri/icons/128x128@2x.png $out/share/icons/hicolor/256x256/apps/com.quiverlauncher.QuiverLauncher.png
  '';

  preFixup = lib.optionalString withFlatpak ''
    gappsWrapperArgs+=(
      --suffix PATH : ${lib.makeBinPath [ flatpak ]}
    )
  '';

  __darwinAllowLocalNetworking = true;
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoRoot = "apps/launcher/src-tauri";
  checkType = "debug";
  dontUseCmakeConfigure = true;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 5;
    hash = "sha256-mvrbjJy2G+sTGKJ0SRgGY8RDiT0HOzaOuq+p9djqtYY=";
    pnpm = pnpm_12;
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Launcher for downloading, installing, and running apps from GitHub and GitLab releases";
    longDescription = ''
      Quiver Launcher downloads, installs, and updates apps and game ports
      from GitHub and GitLab releases. It keeps a personal library with tag
      filters, browses the quiverlauncher.com catalog, manages mods from
      Thunderstore and GameBanana, and runs Windows-only releases on Linux
      through Wine, Proton, or a custom command.

      On Linux, use the `quiver-launcher` package. AppImages
      cannot mount themselves inside it, so on NixOS enable
      `programs.appimage.binfmt = true;` to run them through appimage-run.
    '';
    homepage = "https://quiverlauncher.com";
    changelog = "https://github.com/QuiverLauncher/quiver-launcher/releases/tag/${finalAttrs.src.tag}";
    license =
      with lib.licenses;
      AND [
        bsl11
        unfreeRedistributable
      ];
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.unix;
    mainProgram = "quiver-launcher";
  };
})
