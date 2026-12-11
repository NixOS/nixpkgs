{
  stdenv,
  lib,
  fetchFromGitHub,
  gobject-introspection,
  meson,
  ninja,
  python3Packages,
  wrapGAppsHook3,
  glib,
  gtk3,
  python3,
  webkitgtk_4_1,
  xapp,
  xapp-symbolic-icons,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xepub";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.7";
=======
<<<<<<< HEAD
  version = "1.0.7";
=======
  version = "1.0.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.0.8";
=======
  version = "1.0.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "xapp-project";
    repo = "xepub";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-mXcg4+hdGdGkGXDG/hgKhHONorNUSSRYRKKWL7Yqghg=";
=======
<<<<<<< HEAD
    hash = "sha256-mXcg4+hdGdGkGXDG/hgKhHONorNUSSRYRKKWL7Yqghg=";
=======
    hash = "sha256-X80QAR6+JQzxuzcCQO1YKVZJastGZMvaExYsOcdwcvI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-X80QAR6+JQzxuzcCQO1YKVZJastGZMvaExYsOcdwcvI=";
=======
    hash = "sha256-mXcg4+hdGdGkGXDG/hgKhHONorNUSSRYRKKWL7Yqghg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gobject-introspection
    meson
    ninja
    python3Packages.wrapPython
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    gtk3
    python3
    webkitgtk_4_1
    xapp
  ];

  pythonPath = with python3Packages; [
    pygobject3
    python-xapp
    setproctitle
  ];

  postPatch = ''
    substituteInPlace meson.build --replace-fail "/usr/bin/python3" "python3"
  '';

  preFixup = ''
    buildPythonPath "$out ''${pythonPath[*]}"

    gappsWrapperArgs+=(
      --prefix PYTHONPATH : "$program_PYTHONPATH"
      --prefix XDG_DATA_DIRS : "${lib.makeSearchPath "share" [ xapp-symbolic-icons ]}"
    )
  '';

  meta = {
    description = "EPUB reader for Linux desktops";
    mainProgram = "xepub";
    homepage = "https://github.com/xapp-project/xepub";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
