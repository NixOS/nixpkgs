{
  lib,
  buildPythonPackage,
  fetchPypi,
  nix-update-script,

  # build-system
  hatchling,

  # dependencies
  more-itertools,
  trame-common,
  wslink,
}:
buildPythonPackage (finalAttrs: {
  pname = "trame-server";
  version = "4.2.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) version;
    pname = "trame_server";
    hash = "sha256-nrF3cOyPAto8qCQtrC9EPGzSJvV0oB+omI0KGrjdZ3c=";
  };

  build-system = [ hatchling ];

  dependencies = [
    more-itertools
    trame-common
    wslink
  ];

  pythonImportsCheck = [
    "trame_server"
    "trame_server.client"
    "trame_server.controller"
    "trame_server.core"
    "trame_server.http"
    "trame_server.protocol"
    "trame_server.state"
    "trame_server.ui"
    "trame_server.utils"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Internal server side implementation of trame";
    homepage = "https://github.com/Kitware/trame-server";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ cjshearer ];
  };
})
