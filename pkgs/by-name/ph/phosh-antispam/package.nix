{
  lib,
  stdenv,
  fetchFromGitLab,
  appstream-glib,
  desktop-file-utils,
  gettext,
  glib,
  gtk4,
  libadwaita,
  meson,
  ninja,
  nix-update-script,
  pkg-config,
  wrapGAppsHook4,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "phosh-antispam";
  version = "3.5";

  src = fetchFromGitLab {
    owner = "kop316";
    repo = "phosh-antispam";
    tag = finalAttrs.version;
    hash = "sha256-tyhOmgWDXXZHmGbaGcRLjVdsXITBpRVJ2GoAMJR8mss=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    appstream-glib
    desktop-file-utils
    gettext
    gtk4
    meson
    ninja
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    glib
    gtk4
    libadwaita
  ];

  __structuredAttrs = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Anti-spam program designed to work with Phosh";
    homepage = "https://gitlab.com/kop316/phosh-antispam";
    license = with lib.licenses; [ gpl3Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
  };
})
