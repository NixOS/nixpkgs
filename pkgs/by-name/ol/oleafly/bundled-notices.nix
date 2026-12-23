{ fetchurl }:

{
  "d2/LICENSE" = fetchurl {
    # These npm tarballs omit the respective upstream license texts.
    url = "https://raw.githubusercontent.com/terrastruct/d2/581c91096b62d644fb5168313142c836b7e68e74/LICENSE.txt";
    hash = "sha256-Uk00vJ5o80A+yP7iY1SHSJVv0Slz0Lv+yWcSQZJxWwk=";
  };
  "excalidraw/LICENSE" = fetchurl {
    url = "https://raw.githubusercontent.com/excalidraw/excalidraw/v0.18.1/LICENSE";
    hash = "sha256-E1LSBP25DV5ILBMTnYSLwskwCpp941igpViiPnLQ2L4=";
  };
  "excalidraw/harfbuzzjs-LICENSE" = fetchurl {
    url = "https://raw.githubusercontent.com/harfbuzz/harfbuzzjs/54e9968f3e641534eb4a2480b2c118696974a522/LICENSE";
    hash = "sha256-yFWWWD0bfkz7TyEWXOCYiqvXLoCow6Kraq7twZZegog=";
  };
  "excalidraw/harfbuzz-COPYING" = fetchurl {
    url = "https://raw.githubusercontent.com/harfbuzz/harfbuzz/e079dd20304bacd8d753eee2ceacbaa1a3978a34/COPYING";
    hash = "sha256-uo+BDyRVwvCOLVa7SbcvN/z2jx9PreOJd8/XNyBQrWQ=";
  };
  "excalidraw/fonteditor-core-LICENSE" = fetchurl {
    url = "https://raw.githubusercontent.com/kekee000/fonteditor-core/cff7621adf444a0899ba413dd9339bbcddfda4fc/LICENSE";
    hash = "sha256-VtojSwbktG4tOtfINyHryYSThJlyx+6t+lB5MIJh8LE=";
  };
  # License texts only: the build script does not pin the WOFF2/Brotli commits.
  "excalidraw/woff2-LICENSE" = fetchurl {
    url = "https://raw.githubusercontent.com/google/woff2/v1.0.2/LICENSE";
    hash = "sha256-1Co+Nj2Z2iK4YKt2D6o336l4HXTJ8+1jTQUQkIFhZRM=";
  };
  "excalidraw/brotli-LICENSE" = fetchurl {
    url = "https://raw.githubusercontent.com/google/brotli/v1.0.9/LICENSE";
    hash = "sha256-PRgACONpIqTo2uwRw0x68mT+1ZYtB5JK6pKMOOhmPJQ=";
  };
  "excalidraw/fonts/Assistant-OFL.txt" = fetchurl {
    url = "https://raw.githubusercontent.com/google/fonts/38f49ace70adb7c6cfa5953562eba3fd59a01cb7/ofl/assistant/OFL.txt";
    hash = "sha256-fq9igs+rEiuZ/9YqEi/Ce2w8jyxltW/5s6JbrbxkiH0=";
  };
  "excalidraw/fonts/Cascadia-OFL.txt" = fetchurl {
    url = "https://raw.githubusercontent.com/microsoft/cascadia-code/v2407.24/LICENSE";
    hash = "sha256-UYgs0826ThbyIPRN2wimNcOMROpuCXXbJXT0vm+Vgjg=";
  };
  "excalidraw/fonts/Lilita-OFL.txt" = fetchurl {
    url = "https://raw.githubusercontent.com/google/fonts/38f49ace70adb7c6cfa5953562eba3fd59a01cb7/ofl/lilitaone/OFL.txt";
    hash = "sha256-JV1d67uA6y6nYmRDEfJmonnod48AFWZVpRbit3gaY+E=";
  };
  "excalidraw/fonts/Nunito-OFL.txt" = fetchurl {
    url = "https://raw.githubusercontent.com/google/fonts/38f49ace70adb7c6cfa5953562eba3fd59a01cb7/ofl/nunito/OFL.txt";
    hash = "sha256-WA33bJWh7Fq4eM6yW7PYXGoHaATpyXDIxpcq6ndf32U=";
  };
  "excalidraw/fonts/Virgil-OFL.md" = fetchurl {
    url = "https://raw.githubusercontent.com/excalidraw/virgil/3d4c829dc85b455d4646631ac52bc1517df04217/LICENSE.md";
    hash = "sha256-o6yc3GXvME/7CV2MyHfuk78b/6iCaWk81C3fABZQ/9A=";
  };
  "excalidraw/fonts/Xiaolai-OFL.txt" = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/kose-font/482c704d8ff0a08c8ea3245ceb168c2e37e50d36/OFL.txt";
    hash = "sha256-Dffgm+TCyFCki9i+uc1ks0Oq1JzV0/bPsq0uPSilbKQ=";
  };
  "hunspell-asm/hunspell-NOTICE" = fetchurl {
    url = "https://raw.githubusercontent.com/hunspell/hunspell/v1.6.2/license.hunspell";
    hash = "sha256-QiGY2NLzEY+OKwbbKwu+z8XxULDTyIGR+phNbI2v1CA=";
  };
  "hunspell-asm/hunspell-COPYING.LESSER" = fetchurl {
    url = "https://raw.githubusercontent.com/hunspell/hunspell/v1.6.2/COPYING.LESSER";
    hash = "sha256-2n6rt7r999OuXp8iOqW9we7ORaxWncIbOwN1ILRGR2g=";
  };
  "hunspell-asm/hunspell-COPYING" = fetchurl {
    url = "https://raw.githubusercontent.com/hunspell/hunspell/v1.6.2/COPYING";
    hash = "sha256-jOtLnuWt7d5Hsx6XXB2QxzrSe2sWWh3NgMfFRetluQM=";
  };
  "hunspell-asm/hunspell-COPYING.MPL" = fetchurl {
    url = "https://raw.githubusercontent.com/hunspell/hunspell/v1.6.2/COPYING.MPL";
    hash = "sha256-U2kqLtbGosbsmzLdC4IN+ukeCh/N9iXKntC9+HBfzE8=";
  };
  # The frontend embeds Grommet Icons’ DocumentPdf SVG path.
  "grommet-icons/LICENSE" = fetchurl {
    url = "https://raw.githubusercontent.com/grommet/grommet-icons/cc3aaff574902efbfcdb602f80888cccf0cba546/LICENSE";
    hash = "sha256-jO2TN01RfT9n3VvwOMezEDZ/roEk9IDGiBJr/bAuxAs=";
  };
  "unimath/LPPL-1.3c.txt" = fetchurl {
    url = "https://www.latex-project.org/lppl/lppl-1-3c.txt";
    hash = "sha256-wa5uF5ptKLvVxIP7rMdErMdeki1ZgoHcM5CqsmEm4WM=";
  };
  # Exact package versions from src-tauri/resources/dictionary-packs.json.
  "dictionaries/de_DE/LICENSE" = fetchurl {
    url = "https://cdn.jsdelivr.net/npm/dictionary-de@3.0.0/license";
    hash = "sha256-A6vyAsbiB9QfBUCDyvzLsXSjD2szDqjbo67vCiecuD4=";
  };
  "dictionaries/en_AU/LICENSE" = fetchurl {
    url = "https://cdn.jsdelivr.net/npm/dictionary-en-au@3.0.0/license";
    hash = "sha256-UQo3oTrpLNJZiSEYNLNCdH1rlrzrgMSDAeTRUUL9bQo=";
  };
  "dictionaries/en_GB/LICENSE" = fetchurl {
    url = "https://cdn.jsdelivr.net/npm/dictionary-en-gb@3.0.0/license";
    hash = "sha256-gbZENHtAgEwlgRJn776gJKMLK7FkL++pycUPewu8tn8=";
  };
  "dictionaries/en_US/LICENSE" = fetchurl {
    url = "https://cdn.jsdelivr.net/npm/dictionary-en@4.0.0/license";
    hash = "sha256-Kn6Niuno+syEgYVGriqNg67F6cgKZ1/3iazRwzi1Oz0=";
  };
  "dictionaries/fr_FR/LICENSE" = fetchurl {
    url = "https://cdn.jsdelivr.net/npm/dictionary-fr@3.0.0/license";
    hash = "sha256-DHha68eq6KoAuBY+mzIZqHhamQC3HoVHUgTkilZRztQ=";
  };
  "dictionaries/fr_FR/MPL-2.0.txt" = fetchurl {
    url = "https://www.mozilla.org/media/MPL/2.0/index.815ca599c9df.txt";
    hash = "sha256-+rPda9qyJvHAhjCx3ZF+Efy07F4eAg4sFvg6ChOGPoU=";
  };
}
