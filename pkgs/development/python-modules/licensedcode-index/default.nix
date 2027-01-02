{
  lib,
  buildPythonPackage,
  fetchPypi,
  flot,
}:

buildPythonPackage (finalAttrs: {
  pname = "licensedcode-index";
  version = "33.0.0";
  pyproject = true;

  src = fetchPypi {
    pname = "licensedcode_index";
    inherit (finalAttrs) version;
    hash = "sha256-acfcY7Q0kya/LtU64xOh/rXrRTNBURUP+yY3EyP1BgE=";
  };

  build-system = [ flot ];

  # Data-only pre-built license index package; no test suite
  doCheck = false;

  meta = {
    description = "Pre-built ScanCode licensedb license and license rules index";
    homepage = "https://github.com/aboutcode-org/scancode-toolkit";
    license = with lib.licenses; [
      asl20
      cc-by-40
    ];
    maintainers = [ ];
    teams = with lib.teams; [ ngi ];
  };
})
