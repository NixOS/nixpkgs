{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,

  width ? "Normal",
  hinted ? true,
}:

let
  version = "2.2.0";

  mkFont =
    {
      variant ? "",
      hash,
      isNF ? false,
    }:
    let
      fileName = "IoskeleyMono${if variant != "" then "-${variant}" else ""}${
        if isNF then "-NerdFont" else ""
      }.zip";
      hintDir = if hinted then "Hinted" else "Unhinted";

      pname =
        let
          vPart = if variant != "" then "-${variant}" else "";
          nfPart = if isNF then "-NF" else "";
        in
        "ioskeley-mono${vPart}${nfPart}";
    in
    stdenvNoCC.mkDerivation {
      inherit pname version;

      src = fetchzip {
        url = "https://github.com/ahatem/IoskeleyMono/releases/download/v${version}/${fileName}";
        stripRoot = false;
        inherit hash;
      };

      sourceRoot = if isNF then "source/${width}" else "source/${width}/${hintDir}";

      nativeBuildInputs = [ installFonts ];

      meta = {
        homepage = "https://github.com/ahatem/IoskeleyMono";
        description = "Iosevka configuration mimicking Berkeley Mono, ${width} width${
          if variant != "" then ", ${variant} variant" else ""
        }${if isNF then ", Nerd Font patched" else ""}${if !hinted then ", unhinted" else ""}";
        license = lib.licenses.ofl;
        platforms = lib.platforms.all;
        maintainers = with lib.maintainers; [ nuexq ];
      };
    };
in
{
  # Standard
  standard = mkFont {
    hash = "sha256-kZjfHO6jgTxvoO8IY1vbVOfwfyOK+G7yMvBHAbWQJTA=";
  };

  # Term
  term = mkFont {
    variant = "Term";
    hash = "sha256-YBEV7pIOzc0zbmjnAEL0EXJ1/X0J/BOBsIyP3lP484A=";
  };

  # Term Nerd Font
  term-nf = mkFont {
    variant = "Term";
    isNF = true;
    hash = "sha256-5rEQuzmTEW35FxGdPCnqtZGzdXltxQVdRp2F6LAMI74=";
  };

  # NL
  nl = mkFont {
    variant = "NL";
    hash = "sha256-hENSJWqYBRhISIxTs5+fff1mzMbBhCZcdkzn3hqOoC4=";
  };

  # NL Nerd Font
  nl-nf = mkFont {
    variant = "NL";
    isNF = true;
    hash = "sha256-liQriPHtNy0gPDNu6sw2cO3MrMy9aDAa5Qj7beNMuns=";
  };

  # Nerd Font Standard
  nf = mkFont {
    isNF = true;
    hash = "sha256-58wKG9DnaGKBdqjhue3hd9QEIHTBB6u4vExKCFKTt5g=";
  };
}
