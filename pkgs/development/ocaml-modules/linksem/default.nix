{
  lib,
  fetchFromGitHub,
  stdenv,
  findlib,
  ocaml,
  lem,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-linksem";
  version = "0.8";

  src = fetchFromGitHub {
    owner = "rems-project";
    repo = "linksem";
    tag = finalAttrs.version;
    hash = "sha256-7/YfDK3TruKCckMzAPLRrwBkHRJcX1S+AzXHWRxkZPA=";
  };

  nativeBuildInputs = [
    findlib
    lem
    ocaml
  ];

  propagatedBuildInputs = [ lem ];

  strictDeps = true;

  createFindlibDestdir = true;

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/rems-project/linksem";
    description = "Formalisation of substantial parts of ELF linking and DWARF debug information";
    maintainers = [ ];
    license = lib.licenses.bsd2;
    platforms = ocaml.meta.platforms;
    broken = !(lib.versionAtLeast ocaml.version "4.07");
  };
})
