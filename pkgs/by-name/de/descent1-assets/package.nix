{
  lib,
  stdenv,
  requireFile,
  gogUnpackHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "descent1-assets";
  version = "2.0.0.7";

  src = requireFile rec {
    name = "setup_descent12_${finalAttrs.version}.exe";
    sha256 = "1r1drbfda6czg21f9qqiiwgnkpszxgmcn5bafp5ljddh34swkn3f";
    message = ''
      While the Descent 1 game engine is free, the game assets are not.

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

    mkdir -p $out/share/{games/descent1-assets,doc/descent1-assets/examples}
    pushd "app/descent"
    mv dosbox*.conf $out/share/doc/descent1-assets/examples
    mv *.txt *.pdf  $out/share/doc/descent1-assets
    cp -r * $out/share/games/descent1
    popd

    runHook postInstall
  '';

  meta = {
    description = "Descent 1 assets from GOG";
    homepage = "https://www.dxx-rebirth.com/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ peterhoeg ];
    hydraPlatforms = [ ];
  };
})
