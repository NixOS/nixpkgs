{
  lib,
  stdenv,
  fetchFromGitLab,
  rustPlatform,
  cairo,
  cargo,
  desktop-file-utils,
  gdk-pixbuf,
  gettext,
  glib,
  graphene,
  gtk4,
  libadwaita,
  meson,
  ninja,
  pango,
  pkg-config,
  rustc,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "phosh-wifi-qr-connect";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    group = "World";
    owner = "Phosh";
    repo = "phosh-wifi-qr-connect";
    rev = "117927c92a57c932c20b37757dd35409d1763136";
    hash = "sha256-0RIAm3S2y7X8W3KRGVJU4U5mw4Ni4fvQ1X5gCZcEY58=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-BHzECHtk5kWy/YoWvDMrhUR/CWkpkGlhyyY7+qjPbBE=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cargo
    desktop-file-utils
    gettext
    glib
    meson
    ninja
    pkg-config
    rustc
    rustPlatform.cargoSetupHook
  ];

  buildInputs = [
    cairo
    gdk-pixbuf
    glib
    graphene
    gtk4
    libadwaita
    pango
  ];

  __structuredAttrs = true;

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };
  };

  meta = {
    description = "Connect to Wi-Fi networks from QR codes";
    homepage = "https://gitlab.gnome.org/World/Phosh/phosh-wifi-qr-connect";
    license = with lib.licenses; [ gpl3Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "phosh-wifi-qr-connect";
  };
})
