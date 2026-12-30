{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook4,
  dbus,
  glib,
  gnupg,
  gst_all_1,
  gtk4,
  libadwaita,
  libsoup_3,
  openssl,
  poppler,
  shared-mime-info,
  sqlcipher,
  tzdata,
  webkitgtk_6_0,
  gsettings-desktop-schemas,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hylki";
  version = "2.3.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hyprlab";
    repo = "hylki";
    tag = "v${finalAttrs.version}";
    hash = "sha256-92t0BbqSG5Tl80+esykyw43B0IlEhFO78AJL24qpJAc=";
  };

  cargoHash = "sha256-epLYWPINEefI7gjA9JebxSi/J4rJA5csHxT9rVb1P4c=";

  cargoBuildFlags = [
    "--bin"
    "hylki"
  ];

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    wrapGAppsHook4
    glib
    shared-mime-info
  ];

  buildInputs = [
    dbus
    glib
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gtk4
    gsettings-desktop-schemas
    libadwaita
    libsoup_3
    openssl
    poppler
    sqlcipher
    webkitgtk_6_0
  ];

  nativeCheckInputs = [
    gnupg
    tzdata
  ];

  checkFlags = [
    "--skip=mcp::server::tests::a_stale_socket_is_taken_over_and_a_live_one_is_not"
  ];

  preCheck = ''
    export XDG_DATA_DIRS="${shared-mime-info}/share"
  '';

  postInstall = ''
    install -Dm444 -t "$out/share/applications" data/*.desktop
    install -Dm444 -t "$out/share/icons/hicolor/scalable/apps" \
      data/icons/hicolor/scalable/apps/co.hyprlab.Hylki.svg
    install -Dm444 -t "$out/share/icons/hicolor/symbolic/apps" \
      data/icons/hicolor/symbolic/apps/co.hyprlab.Hylki-symbolic.svg
    install -Dm444 -t "$out/share/metainfo" data/co.hyprlab.Hylki.metainfo.xml
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "GNOME-native email client built with Rust and libadwaita";
    homepage = "https://hyprlab.co/hylki/";
    changelog = "https://github.com/hyprlab/hylki/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.agpl3Plus;
    mainProgram = "hylki";
    maintainers = with lib.maintainers; [ gburd ];
    platforms = lib.platforms.linux;
  };
})
