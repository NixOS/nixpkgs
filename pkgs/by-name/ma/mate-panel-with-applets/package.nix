{
  stdenv,
  lib,
  glib,
  wrapGAppsHook3,
  lndir,
  marco,
  mate-applets,
  mate-indicator-applet,
  mate-netbook,
  mate-notification-daemon,
  mate-media,
  mate-panel,
  mate-power-manager,
  mate-sensors-applet,
  mate-utils,
  applets ? [ ],
  useDefaultApplets ? true,
}:

let
  selectedApplets =
    applets
    ++ (lib.optionals useDefaultApplets [
      mate-applets
      mate-indicator-applet
      mate-netbook
      mate-notification-daemon
      mate-media
      mate-power-manager
      mate-sensors-applet
      mate-utils
    ]);
in
stdenv.mkDerivation {
  pname = "${mate-panel.pname}-with-applets";
  inherit (mate-panel) version outputs;

  src = null;

  paths = [
    mate-panel.out
    mate-panel.man
  ]
  ++ selectedApplets;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [
    glib
    wrapGAppsHook3
  ];

  buildInputs =
    lib.concatMap (x: x.buildInputs) selectedApplets
    ++ selectedApplets
    ++ [ mate-panel ]
    ++ mate-panel.buildInputs
    ++ mate-panel.propagatedBuildInputs;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  preferLocalBuild = true;
  allowSubstitutes = false;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    for i in "''${paths[@]}"; do
      ${lndir}/bin/lndir -silent $i $out
    done

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set MATE_PANEL_APPLETS_DIR "$out/share/mate-panel/applets"
      --set MATE_PANEL_EXTRA_MODULES "$out/lib/mate-panel/applets"
      # Workspace switcher settings
      --prefix XDG_DATA_DIRS : "${glib.getSchemaDataDirPath marco}"
    )
  '';

  __structuredAttrs = true;

  inherit (mate-panel) meta;
}
