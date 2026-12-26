{
  lib,
  appstream,
  blueprint-compiler,
  desktop-file-utils,
  fetchurl,
  glib,
  gnome,
  gobject-introspection,
  gst_all_1,
  gtk4,
  libadwaita,
  meson,
  ninja,
  pkg-config,
  python3Packages,
  wrapGAppsHook4,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "showtime";
  version = "50.1.1";
  pyproject = false;

  src = fetchurl {
    url = "mirror://gnome/sources/showtime/${lib.versions.major finalAttrs.version}/showtime-${finalAttrs.version}.tar.xz";
    hash = "sha256-aRgiLvLoI+4GuLY0k+nBYxfwG4+1IUjfquveFEQ7Tr4=";
  };

  strictDeps = true;

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    appstream
    blueprint-compiler
    desktop-file-utils
    glib # For `glib-compile-schemas`
    gobject-introspection
    gtk4 # For `gtk-update-icon-cache`
    meson
    ninja
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-rs
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    gst_all_1.gstreamer
    libadwaita
  ];

  dependencies = with python3Packages; [ pygobject3 ];

  dontWrapGApps = true;
  makeWrapperArgs = [ "\${gappsWrapperArgs[@]}" ];

  pythonImportsCheck = [ "showtime" ];

  preInstallCheck = ''
    export XDG_DATA_DIRS="${glib.makeSchemaDataDirPath "$out" "$name"}:$XDG_DATA_DIRS"
    export HOME="$TEMPDIR"
  '';

  # HACK: To get rid of unreproducible __pycache__ created by pythonImportsCheck.
  # See https://github.com/NixOS/nixpkgs/issues/469081
  deletePycachePhase = ''
    find $out/lib -type d -name __pycache__ -prune -exec rm -vr {} \;
  '';
  postPhases = [ "deletePycachePhase" ];

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "showtime";
    };
  };

  meta = {
    description = "Watch without distraction";
    homepage = "https://apps.gnome.org/Showtime";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ getchoo ];
    teams = [ lib.teams.gnome ];
    mainProgram = "showtime";
  };
})
