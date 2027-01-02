{
  mkKdeDerivation,
  pkg-config,
  qtsensors,
  qtwayland,
  plasma-keyboard,
  plasma-workspace,
}:
mkKdeDerivation {
  pname = "plasma-mobile";

  extraNativeBuildInputs = [ pkg-config ];
  extraBuildInputs = [
    qtsensors
    qtwayland
  ];

  # FIXME: work around Qt 6.10 cmake API changes
  cmakeFlags = [ "-DQT_FIND_PRIVATE_MODULES=1" ];

  postPatch = ''
    # The mobile env manager writes this desktop file path into KWin's config.
    substituteInPlace envmanager/config.h \
      --replace-fail /usr/share/applications/org.kde.plasma.keyboard.desktop \
        ${plasma-keyboard}/share/applications/org.kde.plasma.keyboard.desktop
  '';

  postFixup = ''
    substituteInPlace "$out/share/wayland-sessions/plasma-mobile.desktop" \
      --replace-fail \
        "$out/libexec/plasma-dbus-run-session-if-needed" \
        "${plasma-workspace}/libexec/plasma-dbus-run-session-if-needed"
  '';
  passthru.providedSessions = [ "plasma-mobile" ];
}
