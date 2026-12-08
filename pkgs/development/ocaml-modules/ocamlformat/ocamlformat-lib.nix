# Version can be selected with the 'version' argument, see generic.nix.
{
  lib,
  callPackage,
  buildDunePackage,
  menhir,
  ...
}@args:

let
  inherit (callPackage ./generic.nix args) src version library_deps;

in
assert (lib.versionAtLeast version "0.25.1");

buildDunePackage {
  pname = "ocamlformat-lib";
  inherit src version;

  nativeBuildInputs = [ menhir ];

  propagatedBuildInputs = library_deps;

  __structuredAttrs = true;
  meta = {
    homepage = "https://github.com/ocaml-ppx/ocamlformat";
    description = "Auto-formatter for OCaml code (library)";
    maintainers = with lib.maintainers; [
      Zimmi48
      Julow
    ];
    license = lib.licenses.mit;
  };
}
