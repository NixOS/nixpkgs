{
  lib,
  stdenv,
  unzip,
  fetchurl,
  installFonts,
}:

let

  hashes = lib.importJSON ./hashes.json;

  maple-font =
    {
      pname,
      hash,
      desc,
      suffix,
    }:
    stdenv.mkDerivation rec {
      inherit pname;
      version = "8.0";
      src = fetchurl {
        url = "https://github.com/subframe7536/Maple-font/releases/download/v${version}/${pname}.zip";
        inherit hash;
      };

      # Work around the "unpacker appears to have produced no directories"
      # case that happens when the archive doesn't have a subdirectory.
      sourceRoot = ".";
      nativeBuildInputs = [
        installFonts
        unzip
      ];

      # installFonts checks if "$webfont" exists and copies any woff files there,
      # this is typically done with a second "webfont" output, resulting in a second derivation
      # we set this to `placeholder "out"` to keep webfonts in the same derivation instead
      webfont = lib.optionalString (suffix == "Woff2") (placeholder "out");

      meta = {
        homepage = "https://github.com/subframe7536/Maple-font";
        description = ''
          Open source ${desc} font with round corner and ligatures for IDE and command line
        '';
        license = lib.licenses.ofl;
        platforms = lib.platforms.all;
        maintainers = with lib.maintainers; [ oluceps ];
      };
    };

  commonTypeVariants = {
    truetype = {
      suffix = "TTF";
      desc = "monospace TrueType";
    };

    truetype-autohint = {
      suffix = "TTF-AutoHint";
      desc = "monospace ttf autohint";
    };

    variable = {
      suffix = "VF";
      desc = "monospace variable";
    };

    woff2 = {
      suffix = "Woff2";
      desc = "WOFF2.0";
    };

    opentype = {
      suffix = "OTF";
      desc = "OpenType";
    };

    NF = {
      suffix = "NF";
      desc = "Nerd Font";
    };

    NF-unhinted = {
      suffix = "NF-unhinted";
      desc = "Nerd Font unhinted";
    };

    NF-CN-unhinted = {
      suffix = "NF-CN-unhinted";
      desc = "Nerd Font CN unhinted";
    };

    NF-TC-unhinted = {
      suffix = "NF-TC-unhinted";
      desc = "Nerd Font TC unhinted";
    };

    NF-JP-unhinted = {
      suffix = "NF-JP-unhinted";
      desc = "Nerd Font JP unhinted";
    };

    NF-KR-unhinted = {
      suffix = "NF-KR-unhinted";
      desc = "Nerd Font KR unhinted";
    };
  };

  extraTypeVariants = {
    NF-VF = {
      suffix = "NF-VF";
      desc = "Nerd Font variable";
    };

    NFMono-unhinted = {
      suffix = "NFMono-unhinted";
      desc = "Nerd Font Mono unhinted";
    };

    NFPropo-unhinted = {
      suffix = "NFPropo-unhinted";
      desc = "Nerd Font Propo unhinted";
    };

    NF-CN = {
      suffix = "NF-CN";
      desc = "Nerd Font CN";
    };

    NF-CN-VF = {
      suffix = "NF-CN-VF";
      desc = "Nerd Font CN variable";
    };

    NF-TC = {
      suffix = "NF-TC";
      desc = "Nerd Font TC";
    };

    NF-TC-VF = {
      suffix = "NF-TC-VF";
      desc = "Nerd Font TC variable";
    };

    NF-JP = {
      suffix = "NF-JP";
      desc = "Nerd Font JP";
    };

    NF-JP-VF = {
      suffix = "NF-JP-VF";
      desc = "Nerd Font JP variable";
    };

    NF-KR = {
      suffix = "NF-KR";
      desc = "Nerd Font KR";
    };

    NF-KR-VF = {
      suffix = "NF-KR-VF";
      desc = "Nerd Font KR variable";
    };
  };

  typeVariants = commonTypeVariants // extraTypeVariants;

  ligatureVariants = {
    No-Ligature = {
      suffix = "NL";
      desc = "No Ligature";
    };
    Normal-Ligature = {
      suffix = "Normal";
      desc = "Normal Ligature";
    };
    Normal-No-Ligature = {
      suffix = "NormalNL";
      desc = "Normal No Ligature";
    };
  };

  widthVariants = {
    Narrow = {
      suffix = "NR";
      desc = "Narrow";
    };
    Slim = {
      suffix = "SL";
      desc = "Slim";
    };
  };

  combinedFonts =
    lib.concatMapAttrs (
      ligName: ligVariant:
      lib.concatMapAttrs (
        typeName: typeVariant:
        let
          pname = "MapleMono${ligVariant.suffix}-${typeVariant.suffix}";
        in
        {
          "${ligVariant.suffix}-${typeVariant.suffix}" = maple-font {
            inherit pname;
            desc = "${ligVariant.desc} ${typeVariant.desc}";
            hash = hashes.${pname};
            inherit (typeVariant) suffix;
          };
        }
      ) typeVariants
    ) ligatureVariants
    // lib.concatMapAttrs (
      widthName: widthVariant:
      lib.concatMapAttrs (
        typeName: typeVariant:
        let
          pname = "MapleMono${widthVariant.suffix}-${typeVariant.suffix}";
        in
        {
          "${widthVariant.suffix}-${typeVariant.suffix}" = maple-font {
            inherit pname;
            desc = "${widthVariant.desc} ${typeVariant.desc}";
            hash = hashes.${pname};
            inherit (typeVariant) suffix;
          };
        }
      ) commonTypeVariants
      // lib.concatMapAttrs (
        ligName: ligVariant:
        lib.concatMapAttrs (
          typeName: typeVariant:
          let
            pname = "MapleMono${ligVariant.suffix}${widthVariant.suffix}-${typeVariant.suffix}";
          in
          {
            "${ligVariant.suffix}${widthVariant.suffix}-${typeVariant.suffix}" = maple-font {
              inherit pname;
              desc = "${ligVariant.desc} ${widthVariant.desc} ${typeVariant.desc}";
              hash = hashes.${pname};
              inherit (typeVariant) suffix;
            };
          }
        ) commonTypeVariants
      ) ligatureVariants
    ) widthVariants
    // lib.mapAttrs (
      _: value:
      let
        pname = "MapleMono-${value.suffix}";
      in
      maple-font {
        inherit pname;
        inherit (value) desc;
        hash = hashes.${pname};
        inherit (value) suffix;
      }
    ) typeVariants;
in
combinedFonts
