{
  lib,
  stdenv,
  fetchzip,
  jdk11,
  bftools,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "raw2ometiff";
  version = "0.10.1";

  src = fetchzip {
    url = "https://github.com/glencoesoftware/raw2ometiff/releases/download/v${finalAttrs.version}/raw2ometiff-${finalAttrs.version}.zip";
    hash = "sha256-ZmWXEI3qjBJ9u2+5IDKrx4DmTAkqSao/bORa75li/ko=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    jdk11
    bftools
  ];

  installPhase = ''
    mkdir -p "$out/bin" "$out/lib/config"
    find . -name "*.jar" -exec install -Dm644 {} "$out/lib/" \;
    find . -name "logback.xml" -exec install -Dm644 {} "$out/lib/config/" \;

    cat > "$out/bin/raw2ometiff" <<EOF
    #!/bin/sh
    exec ${jdk11}/bin/java -cp "$out/lib/*:${bftools}/share/java/bioformats_package.jar" com.glencoesoftware.pyramid.PyramidFromDirectoryWriter "\$@"
    EOF
    chmod +x "$out/bin/raw2ometiff"
  '';

  meta = {
    description = "Java application to convert a directory of tiles to an OME-TIFF pyramid";
    homepage = "https://github.com/glencoesoftware/raw2ometiff";
    license = lib.licenses.gpl2;
    mainProgram = "raw2ometiff";
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    maintainers = with lib.maintainers; [ technics3 ];
  };
})
