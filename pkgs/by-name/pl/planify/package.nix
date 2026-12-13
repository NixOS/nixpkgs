{
  stdenv,
  lib,
  fetchFromGitHub,
  desktop-file-utils,
  meson,
  ninja,
  pkg-config,
  vala,
  wrapGAppsHook4,
  evolution-data-server-gtk4,
  glib,
  glib-networking,
  gnome-online-accounts,
  gst_all_1,
  gtk4,
  gtksourceview5,
  json-glib,
  libadwaita,
  libgee,
  libical,
  libportal-gtk4,
  libsecret,
  libsoup_3,
  libspelling,
  sqlite,
  icu,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "planify";
  version = "4.21.2";

  src = fetchFromGitHub {
    owner = "alainm23";
    repo = "planify";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2YNTodQHgSBbvrETESPBkWb7zoinHowz27eE8HjCkQE=";
    fetchSubmodules = true;
  };

  postPatch = ''
    # Don't check updates
    sed -i -e '/check_for_updates.begin/d' src/Layouts/Sidebar.vala
  '';

  nativeBuildInputs = [
    desktop-file-utils
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    evolution-data-server-gtk4
    glib
    glib-networking
    gnome-online-accounts
    # Needed for GtkMediaStream creation with success.ogg, see #311295.
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gtk4
    gtksourceview5
    json-glib
    libadwaita
    libgee
    libical
    libportal-gtk4
    libsecret
    libsoup_3
    libspelling
    sqlite
    icu
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Task manager with Todoist support designed for GNU/Linux";
    homepage = "https://github.com/alainm23/planify";
    license = lib.licenses.gpl3Plus;
    teams = [ lib.teams.pantheon ];
    maintainers = [ lib.maintainers.MrSom3body ];
    platforms = lib.platforms.linux;
    mainProgram = "io.github.alainm23.planify";
  };
})
