{
  stdenvNoCC,
  unzip,
  makeWrapper,
  pname,
  version,
  src,
  meta,
}:

stdenvNoCC.mkDerivation {
  inherit
    pname
    version
    src
    meta
    ;

  nativeBuildInputs = [
    unzip
    makeWrapper
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    installDir="$TMPDIR/ida-install"
    mkdir -p "$installDir" "$out/Applications" "$out/bin"
    ./*.app/Contents/MacOS/osx-arm64 --mode unattended --prefix "$installDir"

    app="$out/Applications/${meta.mainDarwinApp}"
    cp -R "$installDir"/*.app "$app"
    makeWrapper "$app/Contents/MacOS/ida" "$out/bin/ida" \
      --set IDADIR "$app/Contents/MacOS"

    runHook postInstall
  '';

  # Preserve the vendor's bundle layout and embedded code signatures.
  dontFixup = true;
}
