{
  lib,
  stdenv,
  fetchurl,
  ocaml,
  findlib,
  topkg,
  ocamlbuild,
  cmdliner,
  b0,
}:

{
  pname,
  version,
  nativeBuildInputs ? [ ],
  buildInputs ? [ ],
  ...
}@args:

if (args ? minimalOCamlVersion && lib.versionOlder ocaml.version args.minimalOCamlVersion) then
  throw "${pname}-${version} is not available for OCaml ${ocaml.version}"
else
  stdenv.mkDerivation (
    {

      dontAddStaticConfigureFlags = true;
      configurePlatforms = [ ];

      inherit (topkg) buildPhase installPhase;

    }
    // (removeAttrs args [ "minimalOCamlVersion" ])
    // {

      name = "ocaml${ocaml.version}-${pname}-${version}";

      nativeBuildInputs = [
        ocaml
        findlib
        ocamlbuild
        topkg
      ]
      ++ nativeBuildInputs;
      buildInputs = [ topkg ] ++ buildInputs;

      __structuredAttrs =
        if args ? structuredAttrs then
          lib.warn "Explicitly setting `__structuredAttrs` for ocaml${ocaml.version}-${pname}-${version} via buildTopkgPackage has no effect" true
        else
          true;

      strictDeps =
        if args ? strictDeps then
          lib.warn "Explicitly setting `strictDeps` for ocaml${ocaml.version}-${pname}-${version} via buildTopkgPackage has no effect" true
        else
          true;

      meta = (args.meta or { }) // {
        platforms = args.meta.platforms or ocaml.meta.platforms;
      };

    }
  )
