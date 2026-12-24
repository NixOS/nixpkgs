{
  buildDunePackage,
  lib,
  fetchFromGitHub,
  ocsigen-toolkit,
  pgocaml_ppx,
  safepass,
  yojson,
  cohttp-lwt-unix,
  eliom,
  resource-pooling,
  ocsigen-ppx-rpc,
  ocsigen-dune-rules,
  js_of_ocaml-ppx_deriving_json,
}:

buildDunePackage (finalAttrs: {
  pname = "ocsigen-start";
  version = "9.0.0";

  minimalOCamlVersion = "5.3";

  nativeBuildInputs = [
    eliom
    ocsigen-dune-rules
  ];
  buildInputs = [
    ocsigen-ppx-rpc
    js_of_ocaml-ppx_deriving_json
  ];
  propagatedBuildInputs = [
    pgocaml_ppx
    safepass
    ocsigen-toolkit
    yojson
    resource-pooling
    cohttp-lwt-unix
  ];

  src = fetchFromGitHub {
    owner = "ocsigen";
    repo = "ocsigen-start";
    tag = finalAttrs.version;
    hash = "sha256-Mcv0nj1GTV3vrOUA1KpJuQdriHE23+1fcbTPre3MX4o=";
  };

  postInstall = ''
    ln -s $OCAMLFIND_DESTDIR/eliom/templates $dev/eliom-distillery-templates
  '';

  meta = {
    homepage = "http://ocsigen.org/ocsigen-start";
    description = "Eliom application skeleton";
    longDescription = ''
      An Eliom application skeleton, ready to use to build your own application with users, (pre)registration, notifications, etc.
    '';
    license = lib.licenses.lgpl21Only;
    maintainers = [ lib.maintainers.gal_bolle ];
  };

})
