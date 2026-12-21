{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  makeBinaryWrapper,
  installShellFiles,
  pkg-config,
  protobuf,
  dbus,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  wayland,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clipcat";
  version = "0.32.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "xrelkd";
    repo = "clipcat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6bQuEIt5DCj7wxSPDPD71PscMF5fz5wlAe/XOajCelc=";
  };

  cargoHash = "sha256-/oGT/64FjfJlN63jbJrPhQIyQ4dyse2xwlkjo3nk8Cw=";

  nativeBuildInputs = [
    pkg-config
    protobuf
    installShellFiles
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    makeBinaryWrapper
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    dbus
    libGL
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    wayland
  ];

  postInstall =
    lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      for cmd in clipcatd clipcatctl clipcat-menu clipcat-notify clipcat-gui; do
        installShellCompletion --cmd $cmd \
          --bash <($out/bin/$cmd completions bash) \
          --fish <($out/bin/$cmd completions fish) \
          --zsh  <($out/bin/$cmd completions zsh)
      done
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      if [ -f assets/desktop/clipcat-gui.desktop ]; then
        install -Dm644 assets/desktop/clipcat-gui.desktop \
          $out/share/applications/clipcat-gui.desktop
        substituteInPlace $out/share/applications/clipcat-gui.desktop \
          --replace-fail "Exec=clipcat-gui" "Exec=$out/bin/clipcat-gui"
      fi

      for size in 16 22 24 32 48 64 128 256 512; do
        icon="assets/icons/hicolor/''${size}x''${size}/apps/clipcat.png"
        if [ -f "$icon" ]; then
          install -Dm644 "$icon" \
            "$out/share/icons/hicolor/''${size}x''${size}/apps/clipcat.png"
        fi
      done

      tray_icon="assets/icons/hicolor/scalable/apps/clipcat-tray.svg"
      if [ -f "$tray_icon" ]; then
        install -Dm644 "$tray_icon" \
          "$out/share/icons/hicolor/scalable/apps/clipcat-tray.svg"
      fi
    '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    for program in clipcatd clipcat-notify; do
      wrapProgram "$out/bin/$program" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ wayland ]}"
    done

    wrapProgram "$out/bin/clipcat-gui" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libGL
          libx11
          libxcb
          libxcursor
          libxi
          libxkbcommon
          libxrandr
          wayland
        ]
      }"
  '';

  meta = {
    description = "Clipboard Manager written in Rust Programming Language";
    homepage = "https://github.com/xrelkd/clipcat";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      xrelkd
      bot-wxt1221
    ];
    mainProgram = "clipcatd";
  };
})
