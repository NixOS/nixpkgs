{
  adwaita-icon-theme,
  appstream,
  aws-lc,
  cargo,
  desktop-file-utils,
  fetchFromGitHub,
  gdk-pixbuf,
  gettext,
  glib,
  gnome-console,
  gtk3,
  gtk4,
  gtksourceview5,
  lib,
  libadwaita,
  librsvg,
  meson,
  nix-update-script,
  nixos-appstream-data,
  ninja,
  openssl,
  pkg-config,
  polkit,
  rustPlatform,
  rustc,
  sqlite,
  stdenv,
  wrapGAppsHook4,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nix-software-center";
  version = "0.5.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "xinux-org";
    repo = "software-center";
    tag = finalAttrs.version;
    hash = "sha256-eg9IgoRTlb1xe7WOGxCv+/CalTLU9JBh7vIdoU6JKM4=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-Zl+W0e0vt9kLgh3CK8YHttVwzXdof6jJRdolbR6GRU8=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    appstream
    cargo
    desktop-file-utils
    gettext
    glib
    gtk4
    meson
    ninja
    pkg-config
    rustPlatform.cargoSetupHook
    rustc
    wrapGAppsHook4
  ];

  buildInputs = [
    adwaita-icon-theme
    aws-lc
    gdk-pixbuf
    glib
    gtk4
    gtksourceview5
    libadwaita
    librsvg
    openssl
    polkit
    sqlite
  ];

  postPatch = ''
    substituteInPlace src/lib.rs \
      --replace-fail "./result/share/app-info" "${nixos-appstream-data}/share/app-info"

    # appstream 1.2 uses --no-net rather than the upstream --nonet spelling.
    substituteInPlace data/meson.build \
      --replace-fail "--nonet" "--no-net"
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : "${
        lib.makeBinPath [
          gtk3
          sqlite
          gnome-console
        ]
      }"
    )
  '';

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Software center for Nix built with GTK4 and libadwaita";
    homepage = "https://github.com/xinux-org/software-center";
    changelog = "https://github.com/xinux-org/software-center/blob/${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      gpl3Plus
      cc-by-40
      cc0
    ];
    maintainers = with lib.maintainers; [
      bahrom04
      rachalaraj
    ];
    mainProgram = "nix-software-center";
    platforms = lib.platforms.linux;
  };
})
