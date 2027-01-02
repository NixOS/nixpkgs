{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  libphidget22,
}:

buildPythonPackage (finalAttrs: {
  pname = "phidget22";
  version = "1.26.20260821";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-UCBU5bFJ72/hjmqfnL9jaCAqA0b2ofnVg2SO0+tUWWU=";
  };

  postPatch = ''
    substituteInPlace Phidget22/_phidget_support.py \
      --replace-fail 'cdll.LoadLibrary("libphidget22.so.0")' \
                     'cdll.LoadLibrary("${lib.getLib libphidget22}/lib/libphidget22.so.0")'
  '';

  build-system = [ setuptools ];

  pythonImportsCheck = [ "Phidget22" ];

  meta = {
    description = "Python bindings to the native C library for Phidget devices";
    homepage = "https://www.phidgets.com/docs/Language_-_Python";
    changelog = "https://www.phidgets.com/?view=changelog";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ bohreromir ];
    platforms = lib.platforms.linux;
  };
})
