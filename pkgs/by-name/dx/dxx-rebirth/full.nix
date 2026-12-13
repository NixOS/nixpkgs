{
  lib,
  stdenv,
  makeWrapper,
  dxx-rebirth,
  descent2-assets,
}:

let
  generic =
    ver: assets:
    stdenv.mkDerivation {
      pname = "d${toString ver}x-rebirth-full";
      inherit (assets) version;

      nativeBuildInputs = [ makeWrapper ];

      buildCommand = ''
        mkdir -p $out/bin

        makeWrapper ${dxx-rebirth}/bin/d${toString ver}x-rebirth $out/bin/descent${toString ver} \
          --add-flags "-hogdir ${assets}/share/games/descent${toString ver}"
      '';

      meta = {
        description = "Descent ${toString ver} using the DXX-Rebirth project engine and game assets from GOG";
        homepage = "https://www.dxx-rebirth.com/";
        license = with lib.licenses; [
          free
          unfree
        ];
        maintainers = with lib.maintainers; [ peterhoeg ];
        platforms = with lib.platforms; linux;
        hydraPlatforms = [ ];
      };
    };

in
{
  d2x-rebirth-full = generic 2 descent2-assets;
}
