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
  version = "5.0.0";

  src = fetchFromGitHub {
    owner = "ocsigen";
    repo = "ocsigen-toolkit";
    tag = finalAttrs.version;
    hash = "sha256-r1Lfc1XNgTntVswFC98vqWY+1AF9/Fj7ETFN7mTrsZM=";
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
