{
  wrapGAppsHook4,
  glib,
  lib,
  stdenv,
  lndir,
  switchboard,
  switchboardPlugs,
  plugs,
  # Only useful to disable for development testing.
  useDefaultPlugs ? true,
  testName ? null,
}:

let
  selectedPlugs =
    if plugs == null then
      switchboardPlugs
    else
      plugs ++ (lib.optionals useDefaultPlugs switchboardPlugs);

  testingName = lib.optionalString (testName != null) "${testName}-";
in
stdenv.mkDerivation {
  pname = "${testingName}${switchboard.pname}-with-plugs";
  inherit (switchboard) version;

  src = null;

  paths = [
    switchboard
  ]
  ++ selectedPlugs;

  nativeBuildInputs = [
    glib
    lndir
    wrapGAppsHook4
  ];

  buildInputs = lib.concatMap (x: x.buildInputs) selectedPlugs ++ selectedPlugs;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  # $output/lib/systemd/user is already a symlink
  dontMoveSystemdUserUnits = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # $output/lib/systemd/user is already a symlink
  dontMoveSystemdUserUnits = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  preferLocalBuild = true;
  allowSubstitutes = false;
  strictDeps = true;

  installPhase = ''
    mkdir -p $out
    for i in "''${paths[@]}"; do
      lndir -silent $i $out
    done

    dbus_file="share/dbus-1/services/io.elementary.settings.service"
    rm -f "$out/$dbus_file"
    substitute "${switchboard}/$dbus_file" "$out/$dbus_file" \
      --replace-fail "${switchboard}" "$out"
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set SWITCHBOARD_PLUGS_PATH "$out/lib/switchboard-3"
    )
  '';

  __structuredAttrs = true;

  inherit (switchboard) meta;
}
