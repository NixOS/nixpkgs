{
  pname,
  version,
  src,
  meta,

  makeWrapper,
  stdenvNoCC,
  unzip,
}:

stdenvNoCC.mkDerivation {
  inherit
    pname
    version
    src
    meta
    ;

  nativeBuildInputs = [
    makeWrapper
    unzip
  ];

  strictDeps = true;
  __structuredAttrs = true;

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications $out/bin
    cp -R Vibe.app $out/Applications
    makeWrapper $out/Applications/Vibe.app/Contents/MacOS/Vibe $out/bin/${pname}

    runHook postInstall
  '';
}
