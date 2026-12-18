{
  lib,
  mkOpenfirePlugin,
}:

mkOpenfirePlugin {
  pname = "openfire-rest-api-plugin";
  owner = "igniterealtime";
  repo = "openfire-restAPI-plugin";
  version = "1.12.0";
  srcHash = "sha256-XA9vBjETcTPgGotZak2v16MsXsZcBZVG6ysFttYq5EU=";
  mvnHash = "sha256-vz0fpsBkuuML3WKhIEv2rzpkfVyEOVFPnV43da2EBD0=";
  jarName = "restAPI";
  minServerVersion = "5.0.0";

  meta = {
    description = "Administration of an Openfire server through a REST API";
    homepage = "https://github.com/igniterealtime/openfire-restAPI-plugin";
    license = lib.licenses.asl20;
    teams = with lib.teams; [ ngi ];
  };
}
