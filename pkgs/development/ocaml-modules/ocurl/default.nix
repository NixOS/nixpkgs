{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  ocaml,
  findlib,
  curl,
  lwt,
  lwt_ppx,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocurl";
  version = "0.9.2";

  src = fetchurl {
    url = "https://github.com/ygrek/ocurl/releases/download/${finalAttrs.version}/ocurl-${finalAttrs.version}.tar.gz";
    hash = "sha256-4DWXGMh02s1VwLWW5d7h0jtMOUubWmBPGm1hghfWd2M=";
  };

  nativeBuildInputs = [
    pkg-config
    ocaml
    findlib
  ];
  propagatedBuildInputs = [
    curl
    lwt
    lwt_ppx
  ];

  strictDeps = true;

  createFindlibDestdir = true;

  __structuredAttrs = true;

  meta = {
    description = "OCaml bindings to libcurl (deprecated)";
    license = lib.licenses.mit;
    homepage = "https://ygrek.org/p/ocurl/";
    maintainers = with lib.maintainers; [
      dandellion
      bennofs
    ];
    platforms = ocaml.meta.platforms or [ ];
  };
})
