{
  stdenv,
  lib,
  makeWrapper,
  fetchzip,
  jdk11,
  bftools,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "raw2ometiff";
  version = "0.10.1";

  src = fetchzip {
    url = "https://github.com/glencoesoftware/raw2ometiff/releases/download/v${finalAttrs.version}/raw2ometiff-${finalAttrs.version}.zip";
    sha256 = "sha256-ZmWXEI3qjBJ9u2+5IDKrx4DmTAkqSao/bORa75li/ko=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [
    jdk11
    bftools
  ];

  installPhase = ''
    mkdir -p $out/bin $out/lib
    find . -name "*.jar" -exec cp {} $out/lib/ \;

    mkdir -p $out/lib/config
    find . -name "logback.xml" -exec cp {} $out/lib/config/logback.xml \;

    cat <<EOF > $out/bin/raw2ometiff
      #!/bin/sh
      exec ${jdk11}/bin/java -cp "$out/lib/*:${bftools}/share/java/bioformats_package.jar" com.glencoesoftware.pyramid.PyramidFromDirectoryWriter "\$@"
    EOF

    chmod +x $out/bin/raw2ometiff
  '';

  meta = with lib; {
    description = "Java application to convert a directory of tiles to an OME-TIFF pyramid";
    homepage = "https://github.com/glencoesoftware/raw2ometiff";
    license = licenses.gpl2;
    platforms = platforms.all;
    sourceProvenance = with sourceTypes; [ binaryBytecode ];
    maintainers = with lib.maintainers; [ technics3 ];
  };
})
