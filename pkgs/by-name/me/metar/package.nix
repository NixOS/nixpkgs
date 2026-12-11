{
  lib,
  stdenv,
  fetchFromGitHub,
  curl,
}:

stdenv.mkDerivation {
  pname = "metar";
  version = "0-unstable-2017-02-17";

  src = fetchFromGitHub {
    owner = "keesL";
    repo = "metar";
    rev = "20e9ca69faea330f6c2493b6829131c24cb55147";
    sha256 = "1fgrlnpasqf1ihh9y6zy6mzzybqx0lxvh7gmv03rjdb55dr42dxj";
  };

  buildInputs = [ curl ];

  meta = {
    homepage = "https://github.com/keesL/metar";
    description = "Downloads weather reports and optionally decodes them";
    longDescription = ''
      METAR reports are meteorogical weather reports for aviation. Metar is a small
      program which downloads weather reports for user-specified stations and
      optionally decodes them into a human-readable format.

      Currently, metar supports decoding date/time, wind, visibility, cloud layers,
      temperature, air pressure and weather phenomena, such as rain, fog, etc. Also,
      more work in the area of clouds need to be done, as support for Cumulus or
      Cumulunimbus is not yet decoded.
    '';
    license = lib.licenses.gpl2Plus;
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ zalakain ];
=======
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ zalakain ];
=======
    maintainers = [ ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    maintainers = [ ];
=======
    maintainers = with lib.maintainers; [ zalakain ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mainProgram = "metar";
  };
}
