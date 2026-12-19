{
  stdenvNoCC,
  lib,
  fetchurl,
  _7zz,
  makeBinaryWrapper,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tunnelblick-bin";
  version = "10.0.3";
  build = "6610";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/Tunnelblick/Tunnelblick/releases/download/v${finalAttrs.version}/Tunnelblick_${finalAttrs.version}_build_${finalAttrs.build}.dmg";
    hash = "sha256-i7Dzi0TGmmwKtKOVnWCR5dNoKvQBnpnEt5Iz/cTqfNw=";
  };

  nativeBuildInputs = [
    _7zz
    makeBinaryWrapper
  ];
  sourceRoot = "Tunnelblick";

  dontFixup = true;

  postInstall = ''
    mkdir -p $out/Applications
    mv Tunnelblick.app $out/Applications/
    makeWrapper $out/Applications/Tunnelblick.app/Contents/MacOS/Tunnelblick $out/bin/tunnelblick
  '';

  meta = {
    description = "Graphical user interface for OpenVPN on macOS";
    homepage = "https://tunnelblick.net";
    mainProgram = "tunnelblick";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.platforms.darwin;
    license = lib.licenses.gpl2Only;
    maintainers = [ lib.maintainers.samemrecebi ];
  };
})
