{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  meson,
  ninja,
  vala,
  pkg-config,
  wrapGAppsHook3,
  appstream,
  desktop-file-utils,
  python3,
  libgee,
  glib,
  gtk3,
  sqlite,
  at-spi2-atk,
  at-spi2-core,
  dbus,
  ibus,
  json-glib,
  pantheon,
  libxtst,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "snippetpixie";
  version = "1.5.4";

  src = fetchFromGitHub {
    owner = "ianmjones";
    repo = "snippetpixie";
    rev = finalAttrs.version;
    sha256 = "sha256-4ZBqSBA4Jfh3OP0Ypf1Ebra6cB639IlxYOpDaz8gVuM=";
  };

  nativeBuildInputs = [
    meson
    ninja
    vala
    pkg-config
    wrapGAppsHook3
    appstream
    desktop-file-utils
    python3
  ];

  buildInputs = [
    libgee
    glib
    gtk3
    sqlite
    at-spi2-atk
    at-spi2-core
    dbus
    ibus
    json-glib
    libxtst
    pantheon.granite
  ];

  doCheck = true;

  postPatch = ''
    chmod +x meson/post_install.py
    patchShebangs meson/post_install.py
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Your little expandable text snippet helper";
    longDescription = ''
      Your little expandable text snippet helper.

      Save your often used text snippets and then expand them whenever you type their abbreviation.

      For example:- "spr`" expands to "Snippet Pixie rules!"

      For non-accessible applications such as browsers and Electron apps, there's a shortcut (default is Ctrl+`) for opening a search window that pastes the selected snippet.
    '';
    homepage = "https://www.snippetpixie.com";
    license = lib.licenses.gpl2Plus;
    teams = [ lib.teams.pantheon ];
    platforms = lib.platforms.linux;
    mainProgram = "com.github.bytepixie.snippetpixie";
  };
})
