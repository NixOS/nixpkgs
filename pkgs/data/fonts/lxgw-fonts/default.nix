{
  lib,
  fetchurl,
  stdenvNoCC,
  installFonts,
  p7zip,
}:

let
  srcs = lib.importJSON ./sources.json;
  fonts = lib.importJSON ./fonts.json;

  mkLxgwFont =
    {
      name,
      fontName,
      repoName,
      license,
      description,
      suffix ? "ttf",
      ...
    }:
    stdenvNoCC.mkDerivation {
      pname = "lxgw-${lib.removePrefix "_" name}";

      version = lib.removePrefix "v" srcs.${repoName}.version;
      src = fetchurl srcs.${repoName}.sources.${fontName};

      dontUnpack = suffix == "ttf";
      dontPatch = true;
      dontConfigure = true;
      dontBuild = true;
      dontFixup = true;

      nativeBuildInputs = [ installFonts ] ++ (lib.optionals (suffix == "7z") [ p7zip ]);

      dontInstallFonts = true;

      installPhase = ''
        runHook preInstall
        ${
          if suffix == "ttf" then
            "install -Dm644 $src $out/share/fonts/truetype/${fontName}.ttf"
          else
            "installFont ttf $out/share/fonts/truetype/${fontName}"
        }
        runHook postInstall
      '';

      passthru.updateScript = ./update.sh;

      meta = {
        inherit description;
        homepage = "https://github.com/lxgw/${repoName}";
        license = lib.licenses.${license};
        platforms = lib.platforms.all;
        maintainers = with lib.maintainers; [ chillcicada ];
      };
    };

  lxgwFonts = lib.pipe fonts [
    (map (font: lib.nameValuePair font.name (mkLxgwFont font)))
    builtins.listToAttrs
  ];
in

lxgwFonts
