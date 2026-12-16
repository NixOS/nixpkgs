{
  stdenv,
  lib,
  makeWrapper,
  fetchzip,
  jdk11,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "raw2ometiff";
  version = "0.10.1";

  src = fetchzip {
    url = "https://github.com/glencoesoftware/raw2ometiff/releases/download/v${finalAttrs.version}/raw2ometiff-${finalAttrs.version}.zip";
    sha256 = "sha256-1f6rajdhvcsgclm9csj8k79mwz7njywn1z7cmdib8kp41vk252p7";
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ jdk11 ];

  installPhase = ''
        mkdir -p $out/bin $out/lib
        
        if [ -d "raw2ometiff-${finalAttrs.version}" ]; then
          cp -r raw2ometiff-${finalAttrs.version}/* $out/lib/
        else
          cp -r . $out/lib/
        fi
        
        cat <<EOF > $out/bin/raw2ometiff
    #!${stdenv.cc}/bin/sh
    exec ${jdk11}/bin/java -jar $out/lib/raw2ometiff-${finalAttrs.version}.jar "\$@"
    EOF
        chmod +x $out/bin/raw2ometiff
  '';

  meta = with lib; {
    description = "Java application to convert a directory of tiles to an OME-TIFF pyramid";
    homepage = "https://github.com/glencoesoftware/raw2ometiff";
    license = licenses.gpl2;
    platforms = platforms.all;
    sourceProvenance = with sourceTypes; [ binaryBytecode ];
    maintainers = [ ];
  };
})
