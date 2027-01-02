{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  wrapGAppsHook3,
  gtk3,
  intltool,
  openssl,
  pilot-link,
  pkg-config,
  sqlite,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "jpilot";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "juddmon";
    repo = "jpilot";
    rev = "v${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-zxocnWAwV1volt4XsuO2O4rZ7iP1S2W2hwieGpTwogw=";
  };

  nativeBuildInputs = [
    autoreconfHook
    intltool
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    openssl
    sqlite
  ];

  preConfigure = ''
    NOCONFIGURE=1 ./autogen.sh
  '';

  configureFlags = [
    "--with-pilot-prefix=${pilot-link}"
    "--with-openssl"
  ];

  meta = {
    description = "Desktop organizer software for the Palm Pilot";
    homepage = "https://www.jpilot.org/";
    license = lib.licenses.gpl2;
    mainProgram = "jpilot";
    maintainers = with lib.maintainers; [ PapayaJackal ];
  };
})
