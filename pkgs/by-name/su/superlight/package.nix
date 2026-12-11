{
  stdenv,
  lib,
  fetchFromGitHub,
  cairo,
  flatpak,
  glib,
  gobject-introspection,
  gtk3,
  hwdata,
  libdrm,
  meson,
  ninja,
  python3,
  python3Packages,
  upower,
  wrapGAppsHook3,
  xapp,
  xapp-symbolic-icons,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "superlight";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.4";
=======
<<<<<<< HEAD
  version = "1.0.4";
=======
  version = "1.0.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.0.7";
=======
  version = "1.0.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "xapp-project";
    repo = "superlight";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ZS+NmjU7nOkh9i96aZWOon7K21zIBLQrvPVa1IcZkWs=";
=======
<<<<<<< HEAD
    hash = "sha256-ZS+NmjU7nOkh9i96aZWOon7K21zIBLQrvPVa1IcZkWs=";
=======
    hash = "sha256-fm2/nRj70laAWhpIgfXOTEhaNW+/0suj/Lbo3RwAZUs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-fm2/nRj70laAWhpIgfXOTEhaNW+/0suj/Lbo3RwAZUs=";
=======
    hash = "sha256-ZS+NmjU7nOkh9i96aZWOon7K21zIBLQrvPVa1IcZkWs=";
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
    python3
    python3Packages.wrapPython
    wrapGAppsHook3
  ];

  buildInputs = [
    cairo
    flatpak
    glib
    gtk3
    python3
    upower
    xapp
  ];

  pythonPath = with python3Packages; [
    pycairo
    pygobject3
    python-xapp
    setproctitle
  ];

  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail "/usr/bin/python3" "python3"

    substituteInPlace superlight/common_proc.py \
      --replace-fail "/usr/share/libdrm/amdgpu.ids" "${libdrm}/share/libdrm/amdgpu.ids" \
      --replace-fail "/usr/share/hwdata/pci.ids" "${hwdata}/share/hwdata/pci.ids"
  '';

  preFixup = ''
    buildPythonPath "$out ''${pythonPath[*]}"

    gappsWrapperArgs+=(
      --prefix PYTHONPATH : "$program_PYTHONPATH"
      --prefix XDG_DATA_DIRS : "${lib.makeSearchPath "share" [ xapp-symbolic-icons ]}"
    )
  '';

  meta = {
    description = "System monitor for Linux desktops";
    mainProgram = "superlight";
    homepage = "https://github.com/xapp-project/superlight";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
