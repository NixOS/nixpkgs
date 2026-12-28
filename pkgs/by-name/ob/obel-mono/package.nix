{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "obel-mono";
  version = "1.004";
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://typographic.systems/download/ObelMono-${finalAttrs.version}-ttf.zip";
    hash = "sha256-9rnpFs9QKpBF9BpItYAEoGqXSlTSBOGx/w3Co3zT9yg=";
  };

  strictDeps = true;
  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Monospace font for terminals, editors and agents";
    homepage = "https://typographic.systems/obel-mono";
    license = lib.licenses.ofl;
    maintainers = [ lib.maintainers.gildrb ];
    platforms = lib.platforms.all;
  };
})
