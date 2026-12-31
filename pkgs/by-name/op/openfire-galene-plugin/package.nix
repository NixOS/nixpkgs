{
  lib,
  mkOpenfirePlugin,
}:

mkOpenfirePlugin {
  pname = "openfire-galene-plugin";
  owner = "igniterealtime";
  repo = "openfire-galene-plugin";
  version = "0.9.7";
  srcHash = "sha256-ECuA+MwUmizBl0aMAw/8KVMtinHK4lpBx11DBP1zp9o=";
  mvnHash = "sha256-HVv1mxr3o1whcLVG8eNNSvrhyzFPQDyDhuDPDgbRShQ=";
  jarName = "galene";
  minServerVersion = "5.0.0";

  meta = {
    description = "Galene video conferencing integration for an Openfire server";
    homepage = "https://github.com/igniterealtime/openfire-galene-plugin";
    license = lib.licenses.asl20;
    teams = with lib.teams; [ ngi ];
  };
}
