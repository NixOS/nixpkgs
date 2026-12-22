{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  meson,
  ninja,
  pkg-config,
  vala,
  wrapGAppsHook4,
  evolution-data-server,
  geoclue2,
  geocode-glib_2,
  granite7,
  gtk4,
  libadwaita,
  libical,
  libportal-gtk4,
  libshumate,
}:

stdenv.mkDerivation rec {
  pname = "elementary-tasks";
  version = "8.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "tasks";
    rev = version;
    hash = "sha256-rQEDd2yPvpX5W1FiaaDKVrqqWtXUvTubJQvNlsO4gH4=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    evolution-data-server
    geoclue2
    geocode-glib_2
    granite7
    gtk4
    libadwaita
    libical
    libportal-gtk4
    libshumate
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://github.com/elementary/tasks";
    description = "Synced tasks and reminders on elementary OS";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
    mainProgram = "io.elementary.tasks";
  };
}
