{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  rustPlatform,
  rustc,
  cargo,
  capnproto,
  blueprint-compiler,
  wrapGAppsHook4,
  desktop-file-utils,
  libadwaita,
  gtksourceview5,
  openssl,
  sqlite,
}:

stdenv.mkDerivation rec {
  pname = "notify-client";
  version = "0.1.6";

  src = fetchFromGitHub {
    owner = "ranfdev";
    repo = "notify";
    rev = "v${version}";
    hash = "sha256-Tup5jI5quGnIvuw54HA2y4noGsa1zv01JiBFCtQOf4Y=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-fMzLKq3aixL3fQn4ogHmYk4rtC2A+2B8D/BPDfJToJw=";
  };

  # Fix build with rust ≥1.100, fixed in ashpd 0.8.2
  postPatch = ''
    substituteInPlace $cargoDepsCopy/*/ashpd-*/src/desktop/clipboard.rs \
      --replace-fail 'self.0.call("SetSelection"' 'self.0.call::<()>("SetSelection"'
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    rustPlatform.cargoSetupHook
    rustc
    cargo
    capnproto
    blueprint-compiler
    wrapGAppsHook4
    desktop-file-utils
  ];

  buildInputs = [
    libadwaita
    gtksourceview5
    openssl
    sqlite
  ];

  meta = {
    description = "Ntfy client application to receive everyday's notifications";
    homepage = "https://github.com/ranfdev/Notify";
    license = lib.licenses.gpl3Plus;
    mainProgram = "notify";
    maintainers = with lib.maintainers; [ aleksana ];
    platforms = lib.platforms.linux;
  };
}
