{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pdfcrack";
  version = "0.22";

  src = fetchurl {
    url = "mirror://sourceforge/pdfcrack/pdfcrack/pdfcrack-${finalAttrs.version}.tar.gz";
    hash = "sha256-Ts+nUxgciKXqMW0gTfxQbpIKnWENteQn//N4NjlcOmc=";
  };

  installPhase = ''
    install -Dt $out/bin pdfcrack
  '';

  meta = {
    homepage = "https://pdfcrack.sourceforge.net/";
    description = "Small command line driven tool for recovering passwords and content from PDF files";
    mainProgram = "pdfcrack";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ qoelet ];
  };
})
