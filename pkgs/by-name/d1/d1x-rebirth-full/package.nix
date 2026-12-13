{
  lib,
  stdenv,
  makeWrapper,
  dxx-rebirth,
  descent1-assets,
}:

stdenv.mkDerivation {
  pname = "d1x-rebirth-full";
  inherit (descent1-assets) version;

  nativeBuildInputs = [ makeWrapper ];

  buildCommand = ''
    mkdir -p $out/bin

    makeWrapper ${dxx-rebirth}/bin/d1x-rebirth $out/bin/descent1 \
      --add-flags "-hogdir ${descent1-assets}/share/games/descent1"
  '';

  meta = {
    description = "Descent 1 using the DXX-Rebirth project engine and game assets from GOG";
    homepage = "https://www.dxx-rebirth.com/";
    license = with lib.licenses; [
      free
      unfree
    ];
    maintainers = with lib.maintainers; [ peterhoeg ];
    platforms = with lib.platforms; linux;
    hydraPlatforms = [ ];
  };
}
