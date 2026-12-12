{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  stdenv,
  alsa-lib,
  gtk3,
  libayatana-appindicator,
  libevdev,
  libGL,
  libglvnd,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  libxtst,
  mesa,
  udev,
  wayland,
  xdotool,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mantle";
  version = "0.0.21";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "samclane";
    repo = "mantle";
    tag = "v${finalAttrs.version}";
    hash = "sha256-L81+uK1rLzO5iY2FyS6JTxTtn/1UqEPkTzrrfX5kSao=";
  };

  cargoHash = "sha256-7MiJzuPJVG6TPiHLTAhqC8DOx+a/sWmbMnCLgN7jNbM=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    alsa-lib
    gtk3
    libayatana-appindicator
    libevdev
    libGL
    libglvnd
    libx11
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    libxtst
    mesa
    udev
    wayland
    xdotool
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "mantle";
      desktopName = "Mantle";
      genericName = "LIFX Controller";
      comment = "Discover and control LIFX smart lights";
      exec = "mantle";
      icon = "mantle";
      terminal = false;
      categories = [ "Utility" ];
    })
  ];

  # Mantle creates logs in the current working directory, so we move it to a consistent location.
  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/mantle \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath finalAttrs.buildInputs} \
      --run 'dir="''${XDG_STATE_HOME:-$HOME/.local/state}/mantle"; mkdir -p "$dir"; cd "$dir"'

    install -Dm644 res/logo32.png $out/share/icons/hicolor/32x32/apps/mantle.png
  '';

  checkFlags = [
    "--skip=app::tests::tray_menu_creation_requires_gtk_init"
  ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Desktop application for discovering and controlling LIFX smart lights";
    homepage = "https://github.com/samclane/mantle";
    changelog = "https://github.com/samclane/mantle/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.JakeHPark ];
    mainProgram = "mantle";
    platforms = [ "x86_64-linux" ];
  };
})
