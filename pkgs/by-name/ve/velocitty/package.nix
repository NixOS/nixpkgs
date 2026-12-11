{
  stdenv,
  lib,
  fetchFromGitHub,
  gettext,
  gobject-introspection,
  gtk4,
  libadwaita,
  meson,
  ninja,
  python3,
  python3Packages,
  vte-gtk4,
  wrapGAppsHook4,
  xapp,
  xapp-symbolic-icons,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "velocitty";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.1";
=======
<<<<<<< HEAD
  version = "1.1.1";
=======
  version = "1.1.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.1.2";
=======
  version = "1.1.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "xapp-project";
    repo = "velocitty";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Uj7tLBpspbnjQukXlkg0CqZOcCeCkc2/K1g6j7dSeqY=";
=======
<<<<<<< HEAD
    hash = "sha256-Uj7tLBpspbnjQukXlkg0CqZOcCeCkc2/K1g6j7dSeqY=";
=======
    hash = "sha256-kpE9DIyKiJL23QXFeDRoNXV+UA6hDVsfBappwZRwUew=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-kpE9DIyKiJL23QXFeDRoNXV+UA6hDVsfBappwZRwUew=";
=======
    hash = "sha256-Uj7tLBpspbnjQukXlkg0CqZOcCeCkc2/K1g6j7dSeqY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gettext
    gobject-introspection
    meson
    ninja
    python3
    python3Packages.wrapPython
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
    python3
    vte-gtk4
    xapp
  ];

  pythonPath = with python3Packages; [
    pygobject3
    python-xapp
    setproctitle
  ];

  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail "/usr/bin/python3" "python3"
  '';

  preFixup = ''
    buildPythonPath "$out ''${pythonPath[*]}"
    patchPythonScript $out/bin/velocitty

    gappsWrapperArgs+=(
      --prefix XDG_DATA_DIRS : "${lib.makeSearchPath "share" [ xapp-symbolic-icons ]}"
    )
  '';

  meta = {
    description = "Terminal emulator for Linux desktops";
    homepage = "https://github.com/xapp-project/velocitty";
    license = lib.licenses.gpl3Plus;
    mainProgram = "velocitty";
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
