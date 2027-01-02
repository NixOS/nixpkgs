{
  lib,
  buildPythonPackage,
  fetchPypi,
  nix-update-script,

  # build-system
  hatchling,

  # dependencies
  trame-common,
}:
buildPythonPackage (finalAttrs: {
  pname = "trame-client";
  version = "4.1.5";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) version;
    pname = "trame_client";
    hash = "sha256-tRd1ii7nl5IvaAXYSCA1u9TQHJDblrfuhq+NusZtgTE=";
  };

  build-system = [ hatchling ];

  dependencies = [ trame-common ];

  postPatch = ''
    find src/trame -type f -name '__init__.py' -delete
  '';

  pythonImportsCheck = [
    "trame_client"
    "trame_client.encoders"
    "trame_client.module"
    "trame_client.ui"
    "trame_client.utils"
    "trame_client.widgets"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Internal client of trame";
    homepage = "https://github.com/Kitware/trame-client";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ cjshearer ];
  };
})
