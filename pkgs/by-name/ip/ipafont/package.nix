{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation {
  pname = "ipafont";
  version = "003.03";

  src = fetchzip {
    url = "https://moji.or.jp/wp-content/ipafont/IPAfont/IPAfont00303.zip";
    hash = "sha256-EzUNKuDNHr0NIXiqX09w99wtz1r2pZurR/izdgzTcAs=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Japanese font package with Mincho and Gothic fonts";
    longDescription = ''
      IPAFont is a Japanese font developed by the Information-technology
      Promotion Agency of Japan. It provides both Mincho and Gothic fonts,
      suitable for both display and printing.
    '';
    homepage = "https://moji.or.jp/ipafont/";
    license = lib.licenses.ipa;
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = [ lib.maintainers.auntie ];
=======
<<<<<<< HEAD
    maintainers = [ lib.maintainers.auntie ];
=======
    maintainers = [ ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    maintainers = [ ];
=======
    maintainers = [ lib.maintainers.auntie ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
}
