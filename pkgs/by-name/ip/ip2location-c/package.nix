{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ip2location-c";
  version = "8.7.1";

  src = fetchFromGitHub {
    owner = "ip2location";
    repo = "IP2Location-C-Library";
    rev = finalAttrs.version;
    sha256 = "sha256-/YOyHMD2S2NYt2gpc4AxDu43wMsSO590RxlN7HoQfcs=";
  };

  nativeBuildInputs = [
    autoreconfHook
  ];

  enableParallelBuilding = true;

  # Checks require a database, which require registration (although sample
  # databases are available, downloading them for just 1 test seems excessive):
  doCheck = false;

  meta = {
    description = "Library to look up locations of host names and IP addresses";
    mainProgram = "ip2location";
    longDescription = ''
      A C library to find the country, region, city,coordinates,
      zip code, time zone, ISP, domain name, connection type, area code,
      weather, MCC, MNC, mobile brand name, elevation and usage type of
      any IP address or host name in the IP2Location databases.
    '';
    homepage = "https://www.ip2location.com/developers/c";
    license = with lib.licenses; [
      gpl3Plus
      lgpl3Plus
    ];
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
