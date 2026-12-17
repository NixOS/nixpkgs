{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "kicad-preflight";
  version = "0.7.1";
  pyproject = true;

  src = fetchPypi {
    pname = "kicad_preflight";
    inherit (finalAttrs) version;
    hash = "sha256-f2X1gqIJFMRpBtrsyCzuqaku+b0JHhAbi4Rw3BCNui8=";
  };

  build-system = with python3Packages; [ setuptools ];

  pythonImportsCheck = [ "preflight" ];

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/kicad-preflight --help > /dev/null

    runHook postInstallCheck
  '';

  meta = {
    description = "Pre-order checks for KiCad PCB projects: BOM, Gerber, netlist/ERC-lite and schematic-PCB parity checks";
    homepage = "https://github.com/RakTikoo/kicad-preflight";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ RakTikoo ];
  };
})
