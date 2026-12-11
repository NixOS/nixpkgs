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

<<<<<<< HEAD
<<<<<<< HEAD
buildDunePackage {
  pname = "ocsigen-start";
  version = "8.0.0+git-2026-11-01";
=======
<<<<<<< HEAD
buildDunePackage {
  pname = "ocsigen-start";
  version = "8.0.0+git-2026-11-01";
=======
buildDunePackage (finalAttrs: {
  pname = "ocsigen-start";
  version = "9.0.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
buildDunePackage (finalAttrs: {
  pname = "ocsigen-start";
  version = "9.0.0";
=======
buildDunePackage {
  pname = "ocsigen-start";
  version = "8.0.0+git-2026-11-01";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "6a01579e13a2fb0dc0f8feb063b8aaeff4009450";
    hash = "sha256-g1ruN8eNx1+PX0oA0uTB1wm5RMLsO8p4owJ2b9BJlDc=";
=======
<<<<<<< HEAD
    rev = "6a01579e13a2fb0dc0f8feb063b8aaeff4009450";
    hash = "sha256-g1ruN8eNx1+PX0oA0uTB1wm5RMLsO8p4owJ2b9BJlDc=";
=======
    tag = finalAttrs.version;
    hash = "sha256-Mcv0nj1GTV3vrOUA1KpJuQdriHE23+1fcbTPre3MX4o=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    tag = finalAttrs.version;
    hash = "sha256-Mcv0nj1GTV3vrOUA1KpJuQdriHE23+1fcbTPre3MX4o=";
=======
    rev = "6a01579e13a2fb0dc0f8feb063b8aaeff4009450";
    hash = "sha256-g1ruN8eNx1+PX0oA0uTB1wm5RMLsO8p4owJ2b9BJlDc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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

<<<<<<< HEAD
<<<<<<< HEAD
}
=======
<<<<<<< HEAD
}
=======
})
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
})
=======
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
