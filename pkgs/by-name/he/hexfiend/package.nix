{
  stdenv,
  lib,
  fetchurl,
  undmg,
  nix-update-script,
}:

let
  urlSuffix = version: if lib.versions.patch == 0 then lib.versions.majorMinor version else version;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hexfiend";
  version = "2.17.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/HexFiend/HexFiend/releases/download/v${finalAttrs.version}/Hex_Fiend_${urlSuffix finalAttrs.version}.dmg";
    hash = "sha256-QpGmpxDpdS+sJtsNtp0VSAd9WJXaZiKTH4yDsDK8FSk=";
  };

  sourceRoot = "Hex Fiend.app";
  nativeBuildInputs = [ undmg ];
  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications/Hex Fiend.app"
    cp -R . "$out/Applications/Hex Fiend.app"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source macOS hex editor";
    homepage = "http://hexfiend.com/";
    changelog = "https://hexfiend.github.io/HexFiend/ReleaseNotes.html";
    license = lib.licenses.bsd2;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ eliandoran ];
    platforms = lib.platforms.darwin;
  };
})
