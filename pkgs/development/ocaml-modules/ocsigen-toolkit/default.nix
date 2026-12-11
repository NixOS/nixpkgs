{
  lib,
  buildDunePackage,
  fetchFromGitHub,
  calendar,
  eliom,
  js_of_ocaml-ppx_deriving_json,
  ocsigen-ppx-rpc,
  ocsigen-dune-rules,
}:

buildDunePackage (finalAttrs: {
  pname = "ocsigen-toolkit";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.3.0+git-2026-11-01";
=======
<<<<<<< HEAD
  version = "4.3.0+git-2026-11-01";
=======
  version = "5.0.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.0.0";
=======
  version = "4.3.0+git-2026-11-01";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "ocsigen";
    repo = "ocsigen-toolkit";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "3866538e5b23e40cb4bcfb4ca180bc27e4194ce1";
    hash = "sha256-+wSpkNputuWwOS/RKvzqNRNlByxqqWZ+2G4o+CpSvtk=";
=======
<<<<<<< HEAD
    rev = "3866538e5b23e40cb4bcfb4ca180bc27e4194ce1";
    hash = "sha256-+wSpkNputuWwOS/RKvzqNRNlByxqqWZ+2G4o+CpSvtk=";
=======
    tag = finalAttrs.version;
    hash = "sha256-r1Lfc1XNgTntVswFC98vqWY+1AF9/Fj7ETFN7mTrsZM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    tag = finalAttrs.version;
    hash = "sha256-r1Lfc1XNgTntVswFC98vqWY+1AF9/Fj7ETFN7mTrsZM=";
=======
    rev = "3866538e5b23e40cb4bcfb4ca180bc27e4194ce1";
    hash = "sha256-+wSpkNputuWwOS/RKvzqNRNlByxqqWZ+2G4o+CpSvtk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    ocsigen-dune-rules
  ];

  buildInputs = [
    js_of_ocaml-ppx_deriving_json
    ocsigen-ppx-rpc
  ];

  propagatedBuildInputs = [
    calendar
    eliom
  ];

  meta = {
    homepage = "http://ocsigen.org/ocsigen-toolkit/";
    description = "User interface widgets for Ocsigen applications";
    license = lib.licenses.lgpl21;
    maintainers = [ lib.maintainers.gal_bolle ];
  };

})
