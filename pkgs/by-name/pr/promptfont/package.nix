{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:
let
  version = "1.16";
in
stdenvNoCC.mkDerivation {
  pname = "promptfont";
  version = version;

  src = fetchzip {
    url = "https://codeberg.org/shinmera/promptfont/releases/download/v${version}/promptfont.zip";
    hash = "sha256-TsJRKQ9Erg4pnKxlsRAr5a4ORPJr/CcKI76Dy4ZNVYw=";
    stripRoot = false;
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ installFonts ];

  outputs = [
    "out"
    "webfont"
  ];

  installPhase = ''
    runHook preInstall

    install -m444 -Dt $out/share/doc/promptfont \
        README.md \
        directory.html \
        editor.js \
        index.css \
        index.html \
        index.js \
        preview.png

    install -m444 -Dt $out/share/promptfont \
        glyphs.json \
        promptfont.cs \
        promptfont.css \
        promptfont.gd \
        promptfont.gml \
        promptfont.lisp \
        promptfont.lua \
        promptfont.py \
        promptfont.rs \
        promptfont.txt \
        tags.txt

    install -m444 -Dt $out/include *.h

    runHook postInstall
  '';

  meta = {
    description = "Font for button prompts and glyphs in games and game-related applications";
    longDescription = ''
      This is a font designed for user interfaces and button prompts in games. It includes the
      base alphabet, icons for keys, gamepad buttons, devices, and a wide variety of general
      user interface icons like stats, actions, items, attributes, and more.
    '';
    homepage = "https://shinmera.com/docs/promptfont/";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ calliecameron ];
  };
}
