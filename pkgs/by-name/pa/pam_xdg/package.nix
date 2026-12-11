{
  stdenv,
  lib,
  fetchurl,
  pam,
  coreutils,
}:
<<<<<<< HEAD
<<<<<<< HEAD
stdenv.mkDerivation rec {
=======
<<<<<<< HEAD
stdenv.mkDerivation rec {
=======
stdenv.mkDerivation (finalAttrs: {
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
stdenv.mkDerivation (finalAttrs: {
=======
stdenv.mkDerivation rec {
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pname = "pam_xdg";
  version = "0.8.5";

  src = fetchurl {
<<<<<<< HEAD
<<<<<<< HEAD
    url = "https://ftp.sdaoden.eu/pam_xdg-${version}.tar.gz";
=======
<<<<<<< HEAD
    url = "https://ftp.sdaoden.eu/pam_xdg-${version}.tar.gz";
=======
    url = "https://ftp.sdaoden.eu/pam_xdg-${finalAttrs.version}.tar.gz";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    url = "https://ftp.sdaoden.eu/pam_xdg-${finalAttrs.version}.tar.gz";
=======
    url = "https://ftp.sdaoden.eu/pam_xdg-${version}.tar.gz";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    sha256 = "sha256-o4Fol6LouBQVLiGMAszEB+zBkBj8C1xMp057AvH3nl4=";
  };

  buildInputs = [
    pam
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  patches = [
    ./fix-aarch64.patch
    ./fix-man-directory.patch
  ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  postPatch = ''
    substituteInPlace pam_xdg.c \
      --replace-fail '"/usr/bin/rm"' '"${coreutils}/bin/rm"'
  '';

  makeFlags = [
    "PREFIX=$(out)"
  ];

  meta = {
    homepage = "https://www.sdaoden.eu/code-pam_xdg.html";
    description = "PAM module that manages XDG Base Directories";
    license = lib.licenses.isc;
    platforms = lib.platforms.unix;
    maintainers = with lib; [ maintainers.aanderse ];
  };
<<<<<<< HEAD
<<<<<<< HEAD
}
=======
<<<<<<< HEAD
}
=======
})
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
})
=======
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
