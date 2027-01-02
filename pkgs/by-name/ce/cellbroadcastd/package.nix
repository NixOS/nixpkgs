{
  lib,
  stdenv,
  fetchzip,
  meson,
  glib,
  pkg-config,
  gmobile,
  mobile-broadband-provider-info,
  modemmanager,
  gettext,
  gobject-introspection,
  vala,
  ninja,
  wrapGAppsHook4,
  directoryListingUpdater,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "cellbroadcastd";
  version = "0.0.3";

  src = fetchzip {
    url = "https://sources.phosh.mobi/releases/cellbroadcastd/cellbroadcastd-${finalAttrs.version}.tar.xz";
    hash = "sha256-T32DXYhMwnPvMDqX0wCt0db1TxJdyQBbKqWr5Ky8xrk=";
  };

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;

  nativeBuildInputs = [
    gettext
    glib
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    glib
    gmobile
    mobile-broadband-provider-info
    modemmanager
    gobject-introspection
  ];

  mesonFlags = [
    (lib.mesonOption "systemd_user_unit_dir" "${placeholder "out"}/lib/systemd/user")
  ];

  passthru = {
    updateScript = directoryListingUpdater {
      pname = "cellbroadcastd";
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Receive, notify about and keep a history of cell broadcast messages";
    homepage = "https://gitlab.freedesktop.org/devrtz/cellbroadcastd";
    license = with lib.licenses; [ gpl3Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "cellbroadcastd";
  };
})
