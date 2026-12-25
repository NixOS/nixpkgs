{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  cargo,
  meson,
  ninja,
  pkg-config,
  rustPlatform,
  rustc,
  wrapGAppsHook4,
  alsa-lib,
  cairo,
  dbus,
  gdk-pixbuf,
  glib,
  gtk4,
  libadwaita,
  openssl,
  pango,
  pipewire,
  sqlite,
  desktop-file-utils,
  libxml2,
  libsecret,
  gnome,
  librsvg,
  webp-pixbuf-loader,
  mpd,
  # Provide mpd on PATH for the standalone player mode
  withMpd ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "euphonica";
  version = "0.99.8-beta-1";

  src = fetchFromGitHub {
    owner = "htkhiem";
    repo = "euphonica";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Z/WSfo1d51NOA45vcWQZRCzpcM/J8Q8fUjnUufzm5hc=";
    fetchSubmodules = true;
  };

  passthru.updateScript = nix-update-script {
    # to be dropped once there are stable releases
    extraArgs = [
      "--version=unstable"
    ];
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-RGqGKBu63iLhN+lAT1VjDshge3XGvvw4ep+w4BZKc8A=";
  };

  mesonBuildType = "release";

  # Standalone mode spawns `mpd` from PATH; suffix so a user-provided mpd wins.
  preFixup = lib.optionalString withMpd ''
    gappsWrapperArgs+=(--suffix PATH : ${lib.makeBinPath [ mpd ]})
  '';

  # Euphonica caches album art as WebP, and gdk-pixbuf's default loaders.cache
  # doesn't include a WebP loader, causing covers to fail to load repeatedly.
  # https://github.com/NixOS/nixpkgs/issues/557510
  postInstall = ''
    export GDK_PIXBUF_MODULE_FILE="${
      gnome._gdkPixbufCacheBuilder_DO_NOT_USE {
        extraLoaders = [
          librsvg
          webp-pixbuf-loader
        ];
      }
    }"
  '';

  nativeBuildInputs = [
    cargo
    meson
    ninja
    pkg-config
    rustPlatform.bindgenHook
    rustPlatform.cargoSetupHook
    rustc
    wrapGAppsHook4
    desktop-file-utils
  ];

  buildInputs = [
    alsa-lib
    cairo
    dbus
    gdk-pixbuf
    glib
    gtk4
    libadwaita
    openssl
    pango
    pipewire
    sqlite
    libxml2
    libsecret
  ];

  meta = {
    description = "MPD client with delusions of grandeur, made with Rust, GTK and Libadwaita";
    homepage = "https://github.com/htkhiem/euphonica";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      paperdigits
      aaravrav
      doronbehar
    ];
    mainProgram = "euphonica";
    platforms = with lib.platforms; linux;
  };
})
