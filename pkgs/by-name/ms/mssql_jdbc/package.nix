{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mssql-jdbc";
  version = "13.6.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/Microsoft/mssql-jdbc/releases/download/v${finalAttrs.version}/mssql-jdbc-${finalAttrs.version}.jre8.jar";
    hash = "sha256-hOLrcTeK8muu5FfLPHXxLSJ4x2mOqX8ELgzDUX4jQOs=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/java
    cp $src $out/share/java/mssql-jdbc.jar

    runHook postInstall
  '';

  meta = {
    description = "Microsoft JDBC Driver for SQL Server";
    homepage = "https://github.com/Microsoft/mssql-jdbc";
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    platforms = lib.platforms.unix;
    license = lib.licenses.mit;
  };
})
