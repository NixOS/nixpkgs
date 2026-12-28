{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  colour,
  fusepy,
  numpy,
  pillow,
  potracer,
  pypng,
  reportlab,
  svglib,
  svgwrite,
}:

buildPythonPackage (finalAttrs: {
  pname = "supernotelib";
  version = "0.7.3";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-gNBnevsWdKKpY8acZWtsGQ7CkHFhpkRX+3YScfswSXs=";
  };

  build-system = [ hatchling ];

  dependencies = [
    colour
    fusepy
    numpy
    pillow
    potracer
    pypng
    reportlab
    svglib
    svgwrite
  ];

  pythonImportsCheck = [ "supernotelib.converter" ];

  meta = {
    description = "Converter for Ratta Supernote .note files";
    homepage = "https://github.com/jya-dev/supernote-tool";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.gildrb ];
    mainProgram = "supernote-tool";
  };
})
