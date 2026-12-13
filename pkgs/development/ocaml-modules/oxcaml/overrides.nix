# OxCaml-specific changes to the OCaml package scope. See ./README.md.
{ fetchFromGitHub }:

final: prev:

let
  oxOpam = import ./opam-repository.nix { inherit fetchFromGitHub; };
  inherit (oxOpam) patchesFor;
  patchSets = import ./patch-sets.nix;

  withPatches =
    pkg: set:
    pkg.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ patchesFor set;
    });

  # Fetches one directory under external/ in the OxCaml repository. Non-cone
  # mode leaves out the top-level files, which dune would take as the project.
  oxcamlSubtree =
    {
      rev,
      dir,
      hash,
    }:
    fetchFromGitHub {
      owner = "oxcaml";
      repo = "oxcaml";
      inherit rev hash;
      sparseCheckout = [ "/${dir}/" ];
      nonConeMode = true;
    };
in

{
  re = final.buildDunePackage {
    pname = "re";
    version = "1.14.0+ox1";
    src = fetchFromGitHub {
      owner = "ocaml";
      repo = "ocaml-re";
      rev = "cb63cdf6d355d7eff97c88c0cf90dd567a0faf06";
      hash = "sha256-xE2ZDEvXXxgNTzFNmh+fEGgz/xir8bnPfF+CnuAgibQ=";
    };
    patches = patchesFor patchSets.re;
    doCheck = false; # requires ounit2, not in the dune -p closure
    propagatedBuildInputs = [ final.seq ];
  };

  # OxCaml keeps its own ocaml-compiler-libs, matching its compiler-libs.
  ocaml-compiler-libs = prev.ocaml-compiler-libs.overrideAttrs (
    old:
    let
      src = oxcamlSubtree {
        rev = "9ef2add23e96c4bac737844a8f087c8e622ec2dc";
        dir = "external/ocaml-compiler-libs";
        hash = "sha256-aixODIN3qJTtv7vvSHSq1Itbi1OvRZ5cLZoQ5Xt1n2s=";
      };
    in
    {
      version = "0.17.0+ox1";
      inherit src;
      sourceRoot = "${src.name}/external/ocaml-compiler-libs";
      patches = patchesFor patchSets.ocaml_compiler_libs;
    }
  );

  uutf = withPatches prev.uutf patchSets.uutf;
  zarith = withPatches prev.zarith patchSets.zarith;
  findlib = withPatches prev.findlib patchSets.findlib;
  ocamlbuild = withPatches prev.ocamlbuild patchSets.ocamlbuild;
  topkg = withPatches prev.topkg patchSets.topkg;

  # js_of_ocaml-compiler requires yojson < 3.0.0.
  yojson = withPatches (prev.yojson.overrideAttrs {
    version = "2.2.2";
    __intentionallyOverridingVersion = true;
  }) patchSets.yojson;

  # The patch does not apply to 6.1.3 and later, which reformatted the sources.
  # The libev stubs do not build against OxCaml's headers.
  lwt = withPatches (
    (prev.lwt.override {
      libev = null;
      version = "6.1.2";
    }).overrideAttrs
      {
        src = fetchFromGitHub {
          owner = "ocsigen";
          repo = "lwt";
          tag = "6.1.2";
          hash = "sha256-9Uxo1ekB3VcvdR4FCVdVWzvPHuVwflYIdD/fWvg0/kc=";
        };
      }
  ) patchSets.lwt;

  bigstringaf = withPatches prev.bigstringaf patchSets.bigstringaf;
  faraday = withPatches prev.faraday patchSets.faraday;

  # The group-domains test needs an OxCaml built with multidomain.
  alcotest = prev.alcotest.overrideAttrs {
    doCheck = final.ocaml.multidomain or false;
  };

  # The tests partially apply functions, which local_ mode rejects.
  qcheck-core = prev.qcheck-core.overrideAttrs { doCheck = false; };
}
