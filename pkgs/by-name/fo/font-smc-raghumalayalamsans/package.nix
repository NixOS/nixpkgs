{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "font-smc-raghumalayalamsans";
  version = "20241013";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://smc.org.in/downloads/fonts/raghumalayalamsans/raghumalayalamsans.zip";
    hash = "sha256-rSM77MiFqRzs67mme8xkJZkw13esB9eG13j8OzytCaA=";
    stripRoot = false;
  };

  dontBuild = true;

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Malayalam sans-serif font originally designed at C-DAC Mumbai";
    longDescription = ''
      RaghuMalayalamSans is a collaborative effort of Hussain K H,
      Prof. R. K. Joshi (typefont design director) and Rajith Kumar K. M.
      (typefont designer), assisted by Nirmal Biswas, Jui Mhatre and
      Supriya Kharkar at C-DAC Mumbai.

      This is the last version maintained by SMC.
    '';
    homepage = "https://smc.org.in/fonts/raghumalayalamsans";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ aashiks ];
  };
})
