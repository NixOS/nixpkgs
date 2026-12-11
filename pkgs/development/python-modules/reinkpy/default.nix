{
  lib,
  buildPythonPackage,
  pythonOlder,
<<<<<<< HEAD
<<<<<<< HEAD
  fetchFromGitea,
=======
<<<<<<< HEAD
  fetchFromGitea,
=======
  fetchFromCodeberg,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchFromCodeberg,
=======
  fetchFromGitea,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  setuptools,
  setuptools-scm,
  pyusb,
  asciimatics,
  pysnmp,
  zeroconf,
}:

buildPythonPackage {
  pname = "reinkpy";
  version = "2.261020.0"; # The proper version would be 2.240918.1-unstable-2026-10-20 but then the package no longer compiles
  pyproject = true;
  disabled = pythonOlder "3.11";

<<<<<<< HEAD
<<<<<<< HEAD
  src = fetchFromGitea {
    domain = "codeberg.org";
=======
<<<<<<< HEAD
  src = fetchFromGitea {
    domain = "codeberg.org";
=======
  src = fetchFromCodeberg {
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  src = fetchFromCodeberg {
=======
  src = fetchFromGitea {
    domain = "codeberg.org";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    owner = "atufi";
    repo = "reinkpy";
    rev = "56af2c8277059f3ddccd9e4b9b51cfac65569531";
    hash = "sha256-XCdU+Q+bMn3IMwceZcxufgbXUqEHRSaBvn8g6yaQ8uc=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    # USB
    pyusb

    # UI
    asciimatics

    # Network (not working, see longDescription below)
    pysnmp
    zeroconf
  ];

  pythonImportsCheck = [ "reinkpy" ];

  meta = with lib; {
    description = "Waste ink counter resetter for some (EPSON) printers";
    longDescription = ''
      Note that the networking portion of this package does not work currently, as Nixpkgs has incompatible versions of some libraries.
      See https://codeberg.org/atufi/reinkpy/issues/29 and https://codeberg.org/atufi/reinkpy/issues/27 for two issues that are caused by this.
      This should work again once https://codeberg.org/atufi/reinkpy/issues/28 has been closed (and the package has been updated).
    '';
    homepage = "https://codeberg.org/atufi/reinkpy";
    license = licenses.agpl3Plus;
    maintainers = with maintainers; [ Luflosi ];
  };
}
