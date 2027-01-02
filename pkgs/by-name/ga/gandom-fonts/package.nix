{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gandom-fonts";
  version = "0.8";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "rastikerdar";
    repo = "gandom-font";
    rev = "v${finalAttrs.version}";
    hash = "sha256-nez8T0TtRLyXxIIR69LrVGde5ThCvA0fLXkYLyYQRV8=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    homepage = "https://github.com/rastikerdar/gandom-font";
    description = "Persian (Farsi) Font - فونت (قلم) فارسی گندم";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = [ ];
  };
})
