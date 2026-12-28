{
  symlinkJoin,
  wrapGAppsHook4,
  gtk4,
  feedbackd,
  librsvg,
  glycin-loaders,
  gst_all_1,
  highscore-unwrapped,
  highscore-bsnes,
  highscore-genesis-plus-gx,
  highscore-mednafen,
  highscore-mgba,
  highscore-mupen64plus,
  highscore-nestopia,
  highscore-picodrive,
  highscore-prosystem,
  highscore-sameboy,
  highscore-stella,
  highscore-melonds,

  # Allow users to override
  cores ? builtins.filter (p: p.meta.available) [
    highscore-bsnes
    highscore-genesis-plus-gx
    highscore-mednafen
    highscore-mgba
    highscore-mupen64plus
    highscore-nestopia
    highscore-picodrive
    highscore-prosystem
    highscore-sameboy
    highscore-stella
    highscore-melonds
  ],
}:

symlinkJoin {
  pname = "highscore";
  inherit (highscore-unwrapped) version meta;

  paths = [ highscore-unwrapped ] ++ cores;

  nativeBuildInputs = [
    wrapGAppsHook4
  ];

  buildInputs = [
    # For gsettings-schemas
    highscore-unwrapped
    gtk4
    feedbackd
    # For GDK_PIXBUF_MODULE_FILE
    librsvg
    # For GST_PLUGIN_SYSTEM_PATH_1_0, used to play sound
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
  ];

  dontWrapGApps = true;

  # symlinkJoin doesn't run other build phases
  postBuild = ''
    rm $out/share/dbus-1/services/app.drey.Highscore{,.SearchProvider}.service
    cp {${highscore-unwrapped},$out}/share/dbus-1/services/app.drey.Highscore.service
    cp {${highscore-unwrapped},$out}/share/dbus-1/services/app.drey.Highscore.SearchProvider.service
    substituteInPlace $out/share/dbus-1/services/app.drey.Highscore{,.SearchProvider}.service \
      --replace-fail "${highscore-unwrapped}" "$out"

    gappsWrapperArgsHook

    makeWrapper ${highscore-unwrapped}/bin/highscore $out/bin/highscore \
      "''${gappsWrapperArgs[@]}" \
      --prefix XDG_DATA_DIRS : "${glycin-loaders}/share" \
      --set HIGHSCORE_CORES_DIR $out/lib/highscore/cores
  '';
}
