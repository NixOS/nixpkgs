{
  installFonts,
  lib,
  stdenvNoCC,
  fetchzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "mno16";
  version = "1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://github.com/sevmeyer/mno16/releases/download/${finalAttrs.version}/mno16-${finalAttrs.version}.zip";
    stripRoot = false;
    hash = "sha256-xJQ9V7GlGUTEeYhqYFl/SemS6iqV0eW85YOn/tLgA+M=";
  };

  outputs = [
    "out"
    "webfont"
  ];

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Minimalist monospaced font";
    homepage = "https://sev.dev/fonts/mno16";
    license = lib.licenses.cc0;
  };
})
