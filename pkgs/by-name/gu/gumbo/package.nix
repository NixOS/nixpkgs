{
  lib,
  stdenv,
  fetchFromCodeberg,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gumbo";
  version = "0.14.2";

  src = fetchFromCodeberg {
    owner = "gumbo-parser";
    repo = "gumbo-parser";
    rev = finalAttrs.version;
    hash = "sha256-55At4jOWZs0cRMA2HGOuo8kTEsjax5la0fP17+VD0lo=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  enableParallelBuilding = true;

  meta = {
    description = "C99 HTML parsing algorithm";
    homepage = "https://codeberg.org/gumbo-parser/gumbo-parser";
    maintainers = [ lib.maintainers.nico202 ];
    platforms = with lib.platforms; linux ++ darwin;
    license = lib.licenses.asl20;
  };
})
