{
  lib,
  buildPythonPackage,
  fetchPypi,
  fetchpatch,

  # Build System
  setuptools,

  # Dependencies
  sphinx,
  mscgen,
}:

buildPythonPackage (finalAttrs: {
  pname = "sphinxcontrib-mscgen";
  version = "0.6-unstable-2025-03-08";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname;
    version = "0.6";
    hash = "sha256-AXfSWRq3CepT/jNOgHxiYT7vkdKZejPu/LeUqxZ8T5A=";
  };
  patches = [
    # Since 2014 all builders have had the `imgpath` property, resulting in
    # the `if hasattr(self.builder, 'imgpath'):` check being invalid.
    # https://github.com/sphinx-doc/sphinx/commit/1e63f34d2eb553262ba068e1a21a29f022a7b9e4
    # Place outputs in the same location regardless of the output format, and
    # use the `format` variable directly when determing whether we need to go
    # through the intermediate `.eps` file format.
    #
    # TODO: Remove this patch at the next point release
    (fetchpatch {
      url = "https://github.com/sphinx-contrib/mscgen/commit/4dfa974b8b89155649c3e737e753195ae46a8645.patch";
      hash = "sha256-rFePFrzO5jN9akBGmgeY1TvIX7nhdMiFXEz9gr1f/PQ=";
    })
  ];
  build-system = [ setuptools ];

  dependencies = [
    mscgen
    sphinx
  ];

  # There are no unit tests
  doCheck = false;

  pythonImportsCheck = [ "sphinxcontrib.mscgen" ];

  pythonNamespaces = [ "sphinxcontrib" ];

  meta = {
    description = "Sphinx extension using mscgen to render diagrams";
    homepage = "https://github.com/sphinx-contrib/mscgen";
    license = lib.licenses.bola11;
    maintainers = [ ];
  };
})
