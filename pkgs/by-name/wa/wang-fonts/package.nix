{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "wang-fonts";
  version = "1.3.0";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
  ];

  src = fetchurl {
    url = "https://storage.googleapis.com/google-code-archive-downloads/v2/code.google.com/wangfonts/wangfonts-${finalAttrs.version}.tar.gz";
    hash = "sha256-dkScZxup9+VlGLPbWBDFAzo66f7zhqbItuteFVkaU+c=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Chinese TrueType fonts by Dr. Hann-Tzong Wang";
    homepage = "https://code.google.com/archive/p/wangfonts/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ sheep ];
    platforms = lib.platforms.all;
  };
})
