{
  lib,
  stdenv,
  fetchurl,
  wrapGAppsHook4,
  cargo,
  desktop-file-utils,
  meson,
  ninja,
  pkg-config,
  rustc,
  glib,
  gtk4,
  libadwaita,
  libxml2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "symbolic-preview";
  version = "0.0.9";

  src = fetchurl {
    url = "https://gitlab.gnome.org/World/design/symbolic-preview/uploads/e2fed158fc0d267f2051302bcf14848b/symbolic-preview-${finalAttrs.version}.tar.xz";
    hash = "sha256-kx+70LCQzzWAw2Xd3fKGq941540IM3Y1+r4Em4MNWbw=";
  };

  # Fix build with rust ≥1.100, fixed in ashpd 0.8.2
  postPatch = ''
    substituteInPlace vendor/ashpd/src/desktop/clipboard.rs \
      --replace-fail 'self.0.call("SetSelection"' 'self.0.call::<()>("SetSelection"'
    # Let cargo accept the changed file
    sed -i 's/"files":{[^}]*}/"files":{}/' vendor/ashpd/.cargo-checksum.json
  '';

  nativeBuildInputs = [
    cargo
    desktop-file-utils
    meson
    ninja
    pkg-config
    rustc
    wrapGAppsHook4
  ];
  buildInputs = [
    glib
    gtk4
    libadwaita
    libxml2
  ];

  meta = {
    homepage = "https://gitlab.gnome.org/World/design/symbolic-preview";
    description = "Symbolics made easy";
    mainProgram = "symbolic-preview";
    maintainers = with lib.maintainers; [ qyliss ];
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    # never built on aarch64-darwin, x86_64-darwin since first introduction in nixpkgs
    broken = stdenv.hostPlatform.isDarwin;
  };
})
