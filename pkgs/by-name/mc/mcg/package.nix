{
  desktop-file-utils,
  fetchFromCodeberg,
  gobject-introspection,
  gtk4,
  libadwaita,
  lib,
  meson,
  ninja,
  python3Packages,
  wrapGAppsHook4,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "CoverGrid";
  version = "4.0.2";

  format = "other";

  src = fetchFromCodeberg {
    owner = "suruatoel";
    repo = "mcg";
    rev = "v${finalAttrs.version}";
    hash = "sha256-zQAsfUcf7MYxaujIVlHsc2D/1t9aDh0gH3c+3CwL7Wg=";
  };

  # The ninja build of the python code doesn't create metadata that importlib can discover.
  # IMO, this isn't worth fixing, as the next release of CoverGrid will include
  # <https://codeberg.org/suruatoel/mcg/commit/377e57ee43ddb35eb74568f4ea811bc9d3458669>, dropping all Python code.
  dontCheckPythonMetadata = true;

  nativeBuildInputs = [
    desktop-file-utils # for update-desktop-database
    gobject-introspection
    gtk4
    wrapGAppsHook4
    meson
    ninja
  ];

  buildInputs = [
    libadwaita
  ];

  dependencies = with python3Packages; [
    pygobject3
    python-dateutil
    keyring
    avahi
  ];

  # Avoid double wrapped binaries. See "When using wrapGApps* hook with special
  # derivers or hooks you can end up with double wrapped binaries" in the Nixpkgs reference manual.
  dontWrapGApps = true;
  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  meta = {
    description = "Client for the Music Player Daemon (MPD), focusing on albums instead of single tracks";
    longDescription = ''
      Client for the Music Player Daemon (MPD), focusing on albums instead of single tracks.
      Also known as CoverGrid.
    '';
    homepage = "https://www.suruatoel.xyz/codes/mcg";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ jfly ];
    platforms = lib.platforms.all;
    mainProgram = "mcg";
  };
})
