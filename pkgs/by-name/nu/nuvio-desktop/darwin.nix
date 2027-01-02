{
  pname,
  version,
  src,
  passthru,
  meta,

  _7zz,
  makeWrapper,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation {
  inherit
    pname
    version
    src
    passthru
    meta
    ;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    _7zz
    makeWrapper
  ];

  sourceRoot = "Nuvio";

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"/Applications
    cp -R Nuvio.app "$out"/Applications/

    makeWrapper "$out"/Applications/Nuvio.app/Contents/MacOS/Nuvio "$out"/bin/nuvio

    runHook postInstall
  '';

  dontFixup = true;
}
