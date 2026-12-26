{
  lib,
  stdenv,
  fetchFromGitHub,
  which,
  ocaml,
  findlib,
  javalib,
}:

let
  pname = "sawja";
  version = "1.5.12";
in
stdenv.mkDerivation {

  pname = "ocaml${ocaml.version}-${pname}";

  inherit version;

  src = fetchFromGitHub {
    owner = "javalib-team";
    repo = pname;
    tag = version;
    hash = "sha256-G1W8/G0TEcldnFnH/NAb9a6ZSGGP2fWTM47lI8bBHnw=";
  };

  nativeBuildInputs = [
    which
    ocaml
    findlib
  ];

  strictDeps = true;

  patches = [
    ./configure.sh.patch
    ./Makefile.config.example.patch
  ];

  createFindlibDestdir = true;

  configureScript = "./configure.sh";
  dontAddPrefix = "true";
  dontAddStaticConfigureFlags = true;
  configurePlatforms = [ ];

  propagatedBuildInputs = [ javalib ];

  __structuredAttrs = true;

  meta = {
    description = "Library written in OCaml, relying on Javalib to provide a high level representation of Java bytecode programs";
    homepage = "https://github.com/javalib-team/sawja";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.vbgl ];
    inherit (ocaml.meta) platforms;
    broken = !(lib.versionAtLeast ocaml.version "4.08");
  };
}
