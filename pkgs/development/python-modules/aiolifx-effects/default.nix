{
  lib,
  fetchPypi,
  buildPythonPackage,
  aiolifx,
}:

buildPythonPackage rec {
  pname = "aiolifx-effects";
  version = "0.4.0";
  format = "setuptools";

  src = fetchPypi {
    inherit version;
    pname = "aiolifx_effects";
    hash = "sha256-BVAy5knNcWWnTdQTCPBMn59rP5U6or1mrMj3uzvIRGI=";
  };

  propagatedBuildInputs = [ aiolifx ];

  # tests are not implemented
  doCheck = false;

  pythonImportsCheck = [ "aiolifx_effects" ];

  meta = {
    changelog = "https://github.com/amelchio/aiolifx_effects/releases/tag/v${version}";
    description = "Light effects (pulse, colorloop ...) for LIFX lights running on aiolifx";
    homepage = "https://github.com/amelchio/aiolifx_effects";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ netixx ];
  };
}
