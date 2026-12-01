# Version can be selected with the 'version' argument, see generic.nix.
{
  lib,
  buildDunePackage,
  ocaml,
  csexp,
  sexplib0,
  callPackage,
  ...
}@args:

let
  # for compat with ocaml-lsp
  version_arg = if lib.versionAtLeast ocaml.version "4.13" then { } else { version = "0.20.0"; };

  inherit (callPackage ./generic.nix (args // version_arg)) src version;

in
buildDunePackage {
  pname = "ocamlformat-rpc-lib";
  inherit src version;

  propagatedBuildInputs = [
    csexp
    sexplib0
  ];

  __structuredAttrs = true;
  meta = {
    homepage = "https://github.com/ocaml-ppx/ocamlformat";
    description = "Auto-formatter for OCaml code (RPC mode)";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      Zimmi48
      Julow
    ];
  };
}
