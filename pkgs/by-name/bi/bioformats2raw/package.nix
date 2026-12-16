{
  stdenv,
  lib,
  makeWrapper,
  fetchzip,
  jdk11,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bioformats2raw";
  version = "0.14.0";

  src = fetchzip {
    url = "https://github.com/glencoesoftware/bioformats2raw/releases/download/v${finalAttrs.version}/bioformats2raw-${finalAttrs.version}.zip";
    sha256 = "sha256-c8m7VtoO+GFUnrAP4a+i1zXccw9XfKILBhsA9i02KbE=";
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ jdk11 ];

  installPhase = ''
            mkdir -p $out/bin $out/lib
            
            if [ -d "bioformats2raw-${finalAttrs.version}" ]; then
              cp -r bioformats2raw-${finalAttrs.version}/* $out/lib/
            else
              cp -r . $out/lib/
            fi
            
            cat <<EOF > $out/bin/bioformats2raw
    #!/bin/sh
    export JAVA_OPTS="--add-opens java.base/java.lang=ALL-UNNAMED"
    exec ${jdk11}/bin/java \$JAVA_OPTS -jar $out/lib/bioformats2raw-${finalAttrs.version}.jar "\$@"
    EOF
            chmod +x $out/bin/bioformats2raw
  '';

  meta = with lib; {
    description = "Java application to convert image file formats to OME-NGFF Zarr";
    homepage = "https://github.com/glencoesoftware/bioformats2raw";
    license = licenses.gpl2;
    platforms = platforms.all;
    sourceProvenance = with sourceTypes; [ binaryBytecode ];
    maintainers = [ ];
  };
})
