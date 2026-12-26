{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  runtimeShell,
  wrapGAppsHook4,
  cairo,
  grim,
  gtk4,
  gtk4-layer-shell,
  libxkbcommon,
  pango,
  slurp,
  wayland,
  wl-clipboard,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wayscriber";
  version = "0.9.33";

  src = fetchFromGitHub {
    owner = "devmobasa";
    repo = "wayscriber";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3KzXoo3Kf5lwzfVBE0df+oxXW1l0hsHABaCjYJR+FKM=";
  };

  env.WAYSCRIBER_NO_UPDATE_CHECK = "1";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];

  # The GTK inputs are required by the default `toolbar-gtk` feature.
  buildInputs = [
    cairo
    gtk4
    gtk4-layer-shell
    libxkbcommon
    pango
    wayland
  ];

  cargoHash = "sha256-FcvxDSYSIrqEyriCnnqa0Jlb0tM6C4Rkg1PJ4iWN47U=";

  # The test suite needs poppler, dbus-daemon, setsid, and installed fonts, and
  # upstream runs it serially because parallel render tests race in the native
  # font stack. Upstream CI runs the full suite.
  doCheck = false;

  postInstall = ''
    install -Dm644 packaging/wayscriber.desktop \
      $out/share/applications/wayscriber.desktop
    install -Dm644 packaging/wayscriber.service \
      $out/lib/systemd/user/wayscriber.service
    substituteInPlace $out/lib/systemd/user/wayscriber.service \
      --replace-fail "/bin/sh" "${runtimeShell}" \
      --replace-fail "/usr/bin/wayscriber" "$out/bin/wayscriber" \
      --replace-fail "/usr/local/bin:/usr/bin:/bin" \
      "/run/current-system/sw/bin:/etc/profiles/per-user/%u/bin:%h/.nix-profile/bin"

    for size in 16 19 22 24 38 64 128; do
      for category in apps status; do
        install -Dm644 packaging/icons/wayscriber-$size.png \
          $out/share/icons/hicolor/''${size}x''${size}/$category/wayscriber.png
      done
    done

    install -Dm644 packaging/icons/wayscriber.svg \
      $out/share/icons/hicolor/scalable/apps/wayscriber.svg
    install -Dm644 packaging/icons/wayscriber-symbolic.svg \
      $out/share/icons/hicolor/symbolic/apps/wayscriber-symbolic.svg
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --suffix PATH : "${
        lib.makeBinPath [
          grim
          slurp
          wl-clipboard
        ]
      }"
    )
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "ZoomIt-like screen annotation tool for Wayland compositors, written in Rust";
    homepage = "https://wayscriber.com";
    changelog = "https://github.com/devmobasa/wayscriber/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      leiserfg
      devmobasa
      PerchunPak
    ];
    mainProgram = "wayscriber";
    platforms = lib.platforms.linux;
  };
})
