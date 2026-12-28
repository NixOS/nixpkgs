{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  cmake,
  glib-networking,
  gtk3,
  libayatana-appindicator,
  librsvg,
  makeBinaryWrapper,
  nix-update-script,
  nixosTests,
  nodejs,
  npmHooks,
  perl,
  pkg-config,
  procps,
  versionCheckHook,
  webkitgtk_4_1,
  wrapGAppsHook3,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yerd";
  version = "2.1.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "forjedio";
    repo = "yerd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P04M0RHn221amP3aR2KNfM1QDig6FFu2LkKUcMkqmPw=";
  };

  postPatch = ''
    # The tray library is opened by name at run time.
    substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail libayatana-appindicator3.so.1 \
      ${libayatana-appindicator}/lib/libayatana-appindicator3.so.1
    # The app writes its own path to ~/.config/autostart. A store path stops
    # working after an update, so write the command name.
    substituteInPlace $cargoDepsCopy/*/tauri-plugin-autostart-*/src/lib.rs \
      --replace-fail '&current_exe.display().to_string()' '"yerd-gui"'
  '';

  cargoHash = "sha256-KcnROxRxRHzEF6q4k4NH7O6DFZvDemzSXXUWp+DWSVE=";

  npmRoot = "apps/yerd-gui";
  npmDeps = fetchNpmDeps {
    src = "${finalAttrs.src}/apps/yerd-gui";
    hash = "sha256-87WsCw0a2Qoat7vwiW5/eVA6otzq1cuvLT58vgsUrR0=";
  };

  nativeBuildInputs = [
    cmake
    makeBinaryWrapper
    nodejs
    npmHooks.npmConfigHook
    perl
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    glib-networking
    gtk3
    libayatana-appindicator
    librsvg
    webkitgtk_4_1
  ];

  # Only a dependency uses CMake.
  dontUseCmakeConfigure = true;

  # The desktop app embeds the built frontend.
  preBuild = ''
    npm --prefix apps/yerd-gui run build
  '';

  # `cargo tauri build` enables custom-protocol. Without it, the app loads the
  # frontend from a development server.
  cargoBuildFlags = [
    "--package=yerd"
    "--package=yerdd"
    "--package=yerd-helper"
    "--package=yerd-gui"
    "--features=tauri/custom-protocol"
  ];

  nativeCheckInputs = [ procps ];

  checkFlags = [
    # These run programs from /usr/bin and /bin, which the sandbox does not have.
    "--skip=create_site::laravel_go::tests::configure_mysql_swaps_the_driver_and_tidies"
    "--skip=network::tests::apply_plan_sets_and_removes_proxy_env"
    "--skip=ops::tests::run_command_propagates_nonzero_exit"
    "--skip=ops::tests::run_command_succeeds_for_true"
    "--skip=site_processes::spawn::tests::a_go_in_the_shim_dir_wins_over_one_on_the_login_path"
    "--skip=site_processes::spawn::tests::launched_path_is_shim_then_login_path_then_cargo_bin"
    "--skip=tools::rustup::tests::install_with_runs_rustup_init_non_interactively"
  ];

  postInstall = ''
    install -Dm644 packaging/arch/yerd-gui.desktop -t $out/share/applications
    for size in 32x32 64x64 128x128; do
      install -Dm644 apps/yerd-gui/src-tauri/icons/$size.png \
        $out/share/icons/hicolor/$size/apps/yerd-gui.png
    done
    install -Dm644 apps/yerd-gui/src-tauri/icons/128x128@2x.png \
      $out/share/icons/hicolor/256x256/apps/yerd-gui.png
  '';

  # Wrap only the app: Yerd finds its daemon by the process name `yerdd`.
  dontWrapGApps = true;
  postFixup = ''
    wrapProgram $out/bin/yerd-gui "''${gappsWrapperArgs[@]}"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests = { inherit (nixosTests) yerd; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Local PHP development environment with .test domains and trusted HTTPS";
    homepage = "https://yerd.app";
    changelog = "https://github.com/forjedio/yerd/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kylekanderson ];
    mainProgram = "yerd";
    platforms = lib.platforms.linux;
  };
})
