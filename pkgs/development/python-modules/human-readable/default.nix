{
  lib,
  fetchPypi,
  buildPythonPackage,
  hatchling,
  hatch-vcs,
}:

buildPythonPackage (finalAttrs: {
  pname = "human-readable";
  version = "2.1.0";
  pyproject = true;

  src = fetchPypi {
    pname = "human_readable";
    inherit (finalAttrs) version;
    hash = "sha256-XPm9VyqukDpNZEOL4lYXfuHsxi8FCvl/fOL1+g0k110=";
  };

  build-system = [
    hatchling
    hatch-vcs
  ];

  pythonImportsCheck = [ "human_readable" ];

  meta = {
    description = "Library to make data intended for machines, readable to humans";
    homepage = "https://github.com/staticdev/human-readable";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ mkg20001 ];
  };
})
