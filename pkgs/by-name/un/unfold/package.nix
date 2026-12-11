{
  stdenv,
  lib,
  fetchFromGitHub,
  _7zz,
  desktop-file-utils,
  gettext,
  gobject-introspection,
  gtk3,
  meson,
  ninja,
  python3,
  python3Packages,
  wrapGAppsHook3,
  xapp,
  xapp-symbolic-icons,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "unfold";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.5";
=======
<<<<<<< HEAD
  version = "1.0.5";
=======
  version = "1.0.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.0.7";
=======
  version = "1.0.5";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "xapp-project";
    repo = "unfold";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-f8NRlra52qp0+Qm6BEt++p2OyYt8Aw70r4HlZl2+O8I=";
=======
<<<<<<< HEAD
    hash = "sha256-f8NRlra52qp0+Qm6BEt++p2OyYt8Aw70r4HlZl2+O8I=";
=======
    hash = "sha256-2cBRARuGCoG/9O9U2v8fA4uSK1ff532TDvr5pkpqtak=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-2cBRARuGCoG/9O9U2v8fA4uSK1ff532TDvr5pkpqtak=";
=======
    hash = "sha256-f8NRlra52qp0+Qm6BEt++p2OyYt8Aw70r4HlZl2+O8I=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    desktop-file-utils
    gettext
    gobject-introspection
    meson
    ninja
    python3
    python3Packages.wrapPython
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    python3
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

    gappsWrapperArgs+=(
      --prefix PATH : "${lib.makeBinPath [ _7zz ]}"
      --prefix PYTHONPATH : "$program_PYTHONPATH"
      --prefix XDG_DATA_DIRS : "${lib.makeSearchPath "share" [ xapp-symbolic-icons ]}"
    )

    wrapGApp $out/share/nemo/actions/unfold-compress-visible
  '';

  meta = {
    description = "Archive manager for Linux desktops";
    homepage = "https://github.com/xapp-project/unfold";
    license = lib.licenses.gpl3Plus;
    mainProgram = "unfold";
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
