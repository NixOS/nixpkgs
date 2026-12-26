{
  lib,
  stdenv,
  makeWrapper,
  dxx-rebirth,
  descent2-assets,
}:

stdenv.mkDerivation {
  pname = "d2x-rebirth-full";
  inherit (descent2-assets) version;

  nativeBuildInputs = [ makeWrapper ];

  buildCommand = ''
    mkdir -p $out/bin

    makeWrapper ${dxx-rebirth}/bin/d2x-rebirth $out/bin/descent2 \
      --add-flags "-hogdir ${descent2-assets}/share/games/descent2"
  '';

  meta = {
    description = "Descent 2 using the DXX-Rebirth project engine and game assets from GOG";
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
