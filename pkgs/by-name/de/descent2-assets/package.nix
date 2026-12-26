{
  lib,
  stdenv,
  requireFile,
  gogUnpackHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "descent2-assets";
  version = "2.0.0.7";

  src = requireFile rec {
    name = "setup_descent12_${finalAttrs.version}.exe";
    sha256 = "1r1drbfda6czg21f9qqiiwgnkpszxgmcn5bafp5ljddh34swkn3f";
    message = ''
      While the Descent 2 game engine is free, the game assets are not.

      Please purchase the game on gog.com and download the Windows installer.

      Once you have downloaded the file, please use the following command and re-run the
      installation:

      nix-prefetch-url file://$PWD/${name}
    '';
  };

  nativeBuildInputs = [ gogUnpackHook ];

  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/{games/descent2-assets,doc/descent2-assets/examples}
    pushd "app/descent 2"
    mv dosbox*.conf $out/share/doc/descent2-assets/examples
    mv *.txt *.pdf  $out/share/doc/descent2-assets
    cp -r * $out/share/games/descent2
    popd

    runHook postInstall
  '';

  meta = {
    description = "Descent ${toString finalAttrs.version} assets from GOG";
    homepage = "https://www.dxx-rebirth.com/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ peterhoeg ];
    hydraPlatforms = [ ];
  };
})
