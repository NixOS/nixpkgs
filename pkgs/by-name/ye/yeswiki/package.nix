{
  lib,
  stdenv,
  fetchurl,
  unzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yeswiki";
  version = "4.8.2";

  # The release archive contains the bundled PHP and JavaScript dependencies.
  src = fetchurl {
    url = "https://github.com/YesWiki/yeswiki/releases/download/v${finalAttrs.version}/yeswiki-v${finalAttrs.version}.zip";
    hash = "sha256-fjmPFhNrbGnz2DKWr4NjZ1dYtT67CTrVgwJzNYOVXyI=";
  };

  nativeBuildInputs = [
    unzip
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/
    cp -R . $out/
    runHook postInstall
  '';

  meta = {
    description = "PHP based wiki system";
    homepage = "https://yeswiki.net/";
    donationPage = "https://yeswiki.net/?SoutenirYesWiki";
    license = lib.licenses.agpl3Only;
    maintainers = [ ];
  };
})
