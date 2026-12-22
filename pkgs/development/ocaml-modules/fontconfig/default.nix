{
  stdenv,
  lib,
  fetchFromGitHub,
  pkg-config,
  fontconfig,
  ocaml,
}:

stdenv.mkDerivation {
  pname = "ocaml${ocaml.version}-fontconfig";
  version = "unstable-2013-11-03";

  src = fetchFromGitHub {
    owner = "flh";
    repo = "ocaml-fontconfig";
    rev = "42daf1697ffcee9c89ee4be3103b6427f7a7b7e5";
    hash = "sha256-0I/8Uc73dM2msmTuaD3E3V4PwVusltHJE9Db2vxfhrs=";
  };

  postPatch = lib.optionalString (lib.versionAtLeast ocaml.version "4.03") ''
    substituteInPlace extract_consts.ml \
      --replace-fail String.lowercase String.lowercase_ascii \
      --replace-fail String.capitalize String.capitalize_ascii
  '';

  nativeBuildInputs = [
    pkg-config
    ocaml
  ];
  buildInputs = [ fontconfig ];

  strictDeps = true;

  makeFlags = [
    "OCAML_STDLIB_DIR=$(out)/lib/ocaml/${lib.getVersion ocaml}/site-lib/"
    "OCAML_HAVE_OCAMLOPT=yes"
  ];

  __structuredAttrs = true;

  meta = {
    description = "Fontconfig bindings for OCaml";
    homepage = "https://github.com/flh/ocaml-fontconfig";
    license = lib.licenses.gpl2Plus;
    platforms = ocaml.meta.platforms;
    maintainers = with lib.maintainers; [ vbgl ];
  };
}
