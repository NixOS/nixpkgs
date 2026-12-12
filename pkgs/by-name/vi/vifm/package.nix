{
  stdenv,
  bashNonInteractive,
  fetchurl,
  makeWrapper,
  perl, # used to generate help tags
  pkg-config,
  ncurses,
  libx11,
  file,
  which,
  groff,

  # adds support for handling removable media (vifm-media). Linux only!
  mediaSupport ? false,
  python3 ? null,
  udisks ? null,
  lib ? null,
  gitUpdater,
}:

let
  isFullPackage = mediaSupport;
in
stdenv.mkDerivation (finalAttrs: {
  pname = if isFullPackage then "vifm-full" else "vifm";
  version = "0.14.5";

  src = fetchurl {
    url = "https://github.com/vifm/vifm/releases/download/v${finalAttrs.version}/vifm-${finalAttrs.version}.tar.bz2";
    hash = "sha256-XeM/1mN86Rzc4WI1jsOT9v5elzTesYM+oWd21hmWBCI=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    perl
    pkg-config
    makeWrapper
    groff
    which
  ];
  buildInputs = [
    ncurses
    libx11
    file
    bashNonInteractive # Shebangs of vifm-pause, vifm-screen-split and vifm-media
  ];

  postPatch = ''
    # Avoid '#!/usr/bin/env perl' references to build help.
    patchShebangs --build src/helpztags
  '';

  enableParallelBuilding = true;

  postFixup =
    let
      path = lib.makeBinPath [
        udisks
        (python3.withPackages (p: [ p.dbus-python ]))
      ];

      wrapVifmMedia = "wrapProgram $out/share/vifm/vifm-media --prefix PATH : ${path}";
    in
    ''
      ${lib.optionalString mediaSupport wrapVifmMedia}
    '';

  passthru.updateScript = gitUpdater {
    url = "https://github.com/vifm/vifm.git";
    rev-prefix = "v";
    ignoredVersions = "beta";
  };

  meta = {
    description = "Vi-like file manager${lib.optionalString isFullPackage "; Includes support for optional features"}";
    mainProgram = "vifm";
    maintainers = with lib.maintainers; [ raskin ];
    platforms = if mediaSupport then lib.platforms.linux else lib.platforms.unix;
    license = lib.licenses.gpl2;
    downloadPage = "https://vifm.info/downloads.shtml";
    homepage = "https://vifm.info/";
    changelog = "https://github.com/vifm/vifm/blob/v${finalAttrs.version}/ChangeLog";
  };
})
