{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  sexpdata,
}:
buildPythonPackage (finalAttrs: {
  pname = "kicad-skip";
  version = "0.2.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "psychogenic";
    repo = "kicad-skip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PFrfaIyh8y9dZNw4oP4IBBIM7PsA5znkDbmMfo8hFT8=";
  };

  build-system = [ setuptools ];

  dependencies = [ sexpdata ];

  pythonImportsCheck = [ "skip" ];

  meta = {
    description = "Manipulate KiCad 7+ s-expression schematic, netlist and PCB files";
    homepage = "https://github.com/psychogenic/kicad-skip";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ doronbehar ];
  };
})
