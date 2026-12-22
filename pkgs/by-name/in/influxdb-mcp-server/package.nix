{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage (finalAttrs: {
  pname = "influxdb-mcp-server";
  version = "0.5.0";

  src = fetchFromGitHub {
    owner = "idoru";
    repo = "influxdb-mcp-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FGIN5nJToLjeZBCkfCVwvgaFQRN4CMX4PBiahYyRdiE=";
  };

  npmDepsHash = "sha256-URhgF0qJodjqfU19PQL2+B2FIFmzt5G+zUg4x74Ncf8=";

  dontNpmBuild = true;

  meta = {
    description = "An MCP Server for querying InfluxDB";
    homepage = "https://github.com/idoru/influxdb-mcp-server";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "influxdb-mcp-server";
    platforms = lib.platforms.all;
  };
})
