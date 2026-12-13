{
  lib,
  stdenvNoCC,
  fetchFromForgejo,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "arashi";
  version = "25.10";

  src = fetchFromForgejo {
    domain = "git.0stormy.xyz";
    owner = "stormy";
    repo = "Arashi";
    tag = finalAttrs.version;
    hash = "sha256-Og0kO018Fk+8uBx40FRZF9B1lnAATPTKmT7A3r36GAA=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons/Arashi
    cp -r . $out/share/icons/Arashi/

    runHook postInstall
  '';

  meta = {
    description = "Arashi icon theme";
    homepage = "https://github.com/0hStormy/Arashi";
    license = lib.licenses.cc-by-sa-40;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ ritascarlet ];
  };
})
