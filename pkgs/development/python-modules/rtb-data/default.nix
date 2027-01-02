{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
}:

buildPythonPackage (finalAttrs: {
  pname = "rtb-data";
  version = "2.0.1";
  pyproject = true;

  src = fetchPypi {
    pname = "rtb_data";
    inherit (finalAttrs) version;
    hash = "sha256-DoVyWOoMaAeA80d3hL/qGi/Pmhpoz1vz29//S6uTkv0=";
  };

  build-system = [ hatchling ];

  # Tests are shipped with PyPI releases
  doCheck = false;

  pythonImportsCheck = [ "rtbdata" ];

  meta = {
    description = "Data files for the Robotics Toolbox for Python";
    homepage = "https://github.com/petercorke/robotics-toolbox-python";
    changelog = "https://github.com/petercorke/robotics-toolbox-python/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      djacu
      a-camarillo
    ];
  };
})
