{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  gettext,
  intltool,
  libtool,
  pkg-config,
  wrapGAppsHook3,
  gobject-introspection,
  gtk3,
  python3Packages,

  withQuartz ? stdenv.hostPlatform.isDarwin,
  withRandr ? stdenv.hostPlatform.isLinux,
  libxcb,
  withDrm ? stdenv.hostPlatform.isLinux,
  libdrm,
  withVidmode ? stdenv.hostPlatform.isLinux,
  libxxf86vm,

  withGeolocation ? true,
  withCoreLocation ? withGeolocation && stdenv.hostPlatform.isDarwin,
  withGeoclue ? withGeolocation && stdenv.hostPlatform.isLinux,
  geoclue2,
  withAppIndicator ? stdenv.hostPlatform.isLinux,
  libappindicator,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "redshift";
  version = "1.12";

  src = fetchFromGitHub {
    owner = "sharpbracket";
    repo = "redshift";
    rev = "v${finalAttrs.version}";
    sha256 = "12cb4gaqkybp4bkkns8pam378izr2mwhr2iy04wkprs2v92j7bz6";
  };

  strictDeps = true;

  depsBuildBuild = [ pkg-config ];

  nativeBuildInputs = [
    autoconf
    automake
    gettext
    intltool
    libtool
    pkg-config
    wrapGAppsHook3
    python3Packages.wrapPython
    gobject-introspection
    python3Packages.python
  ];

  buildInputs = [
    gtk3
  ]
  ++ lib.optional withRandr libxcb
  ++ lib.optional withGeoclue geoclue2
  ++ lib.optional withDrm libdrm
  ++ lib.optional withVidmode libxxf86vm
  ++ lib.optional withAppIndicator libappindicator;

  configureFlags = [
    "--enable-randr=${lib.boolToYesNo withRandr}"
    "--enable-geoclue2=${lib.boolToYesNo withGeoclue}"
    "--enable-drm=${lib.boolToYesNo withDrm}"
    "--enable-vidmode=${lib.boolToYesNo withVidmode}"
    "--enable-quartz=${lib.boolToYesNo withQuartz}"
    "--enable-corelocation=${lib.boolToYesNo withCoreLocation}"
  ];

  pythonPath = [
    python3Packages.pygobject3
    python3Packages.pyxdg
  ];

  preConfigure = "./bootstrap";

  # the geoclue agent may inspect these paths and expect them to be
  # valid without having the correct $PATH set
  postInstall = ''
    substituteInPlace $out/share/applications/redshift.desktop \
      --replace-fail 'Exec=redshift' "Exec=$out/bin/redshift"
    substituteInPlace $out/share/applications/redshift-gtk.desktop \
      --replace-fail 'Exec=redshift-gtk' "Exec=$out/bin/redshift-gtk"
  '';

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  postFixup = ''
    wrapPythonPrograms
    wrapGApp $out/bin/redshift
  '';

  enableParallelBuilding = true;

  meta = {
    description = "Screen color temperature manager";
    longDescription = ''
      Redshift adjusts the color temperature according to the position
      of the sun. A different color temperature is set during night and
      daytime. During twilight and early morning, the color temperature
      transitions smoothly from night to daytime temperature to allow
      your eyes to slowly adapt. At night the color temperature should
      be set to match the lamps in your room.
    '';
    license = lib.licenses.gpl3Plus;
    homepage = "http://jonls.dk/redshift";
    platforms = lib.platforms.unix;
    mainProgram = "redshift";
    maintainers = [ lib.maintainers.kamadorueda ];
  };
})
