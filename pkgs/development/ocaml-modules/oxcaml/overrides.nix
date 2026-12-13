# OxCaml-specific changes to the OCaml package scope. See ./README.md.
{
  lib,
  bash,
  fetchFromGitHub,
  nodejs,
  openssl,
  zstd,
}:

final: prev:

let
  oxOpam = import ./opam-repository.nix { inherit fetchFromGitHub; };
  inherit (oxOpam) patchesFor;
  patchSets = import ./patch-sets.nix;

  janeStreet = lib.recurseIntoAttrs (
    import ../janestreet/0.18-oxcaml.nix {
      # Only this set is v0.18: packages it lacks are still v0.17.
      self = final // {
        janePackage = prev.janePackage.override { defaultVersion = "0.18.0-unstable-2026-11-03"; };
      };
      inherit
        lib
        patchesFor
        patchSets
        bash
        nodejs
        openssl
        zstd
        ;
    }
  );

  withPatches =
    pkg: set:
    pkg.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ patchesFor set;
    });

  # ppxlib_ast is split out of ppxlib so that ppxlib_jane, which ppxlib links,
  # can depend on it without a cycle.
  ppxlibSrc = fetchFromGitHub {
    owner = "ocaml-ppx";
    repo = "ppxlib";
    rev = "1f788de67fd04d7e608376ac26ee57deeeb93fdd";
    hash = "sha256-gryEqVTmTMnTYb1bPlGdWhCpoDUyrs4O3zEYkaau2rw=";
  };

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

  jsOfOCamlSrc = oxcamlSubtree {
    rev = "a66ab3de9bd2d7a79db19fc8f680857f9458c424";
    dir = "external/js_of_ocaml";
    hash = "sha256-49XzIv+sMuGZVSw+RGW0nIdQBk5h6niJsRaDxY1OiE0=";
  };

  jsOfOCamlPackage =
    args:
    final.buildDunePackage (
      {
        version = "6.4.1+ox";
        src = jsOfOCamlSrc;
        sourceRoot = "${jsOfOCamlSrc.name}/external/js_of_ocaml";
      }
      // args
    );

  # OxCaml keeps js_of_ocaml in a subdirectory of its repository, so packages
  # that inherit their src from js_of_ocaml need its sourceRoot too.
  withJsooRoot = pkg: pkg.overrideAttrs { inherit (final.js_of_ocaml) sourceRoot; };

  # The patched angstrom links base, and uri links angstrom. cohttp's tests forbid
  # linking base.
  withoutForbiddenBase =
    pkg:
    pkg.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        find . -name dune -exec sed -i '/(forbidden_libraries base)/d' {} +
      '';
    });

in

{
  ppxlib_ast = final.buildDunePackage {
    pname = "ppxlib_ast";
    version = "0.39.0+ox";
    src = ppxlibSrc;
    patches = patchesFor patchSets.ppxlib_ast;
    propagatedBuildInputs = [
      final.ocaml-compiler-libs
      final.ppx_derivers
      final.sexplib0
      final.stdlib-shims
    ];
  };

  ppxlib = final.buildDunePackage {
    pname = "ppxlib";
    version = "0.39.0+ox";
    src = ppxlibSrc;
    patches = patchesFor patchSets.ppxlib;
    propagatedBuildInputs = [
      final.ppxlib_ast
      final.ppxlib_jane
      final.ocaml-compiler-libs
      final.ppx_derivers
      final.sexplib0
      final.stdlib-shims
    ];
  };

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

  js_of_ocaml-runtime = jsOfOCamlPackage {
    pname = "js_of_ocaml-runtime";
  };

  js_of_ocaml-compiler = jsOfOCamlPackage {
    pname = "js_of_ocaml-compiler";
    patches = patchesFor patchSets.js_of_ocaml_compiler;
    nativeBuildInputs = [ final.menhir ];
    buildInputs = [
      final.cmdliner
      final.ppxlib
    ];
    propagatedBuildInputs = [
      final.js_of_ocaml-runtime
      final.menhirLib
      final.yojson
      final.findlib
      final.sedlex
    ];
  };

  js_of_ocaml = jsOfOCamlPackage {
    pname = "js_of_ocaml";
    buildInputs = [ final.ppxlib ];
    propagatedBuildInputs = [
      final.js_of_ocaml-compiler
      final.js_of_ocaml-runtime
    ];
  };

  js_of_ocaml-ppx = jsOfOCamlPackage {
    pname = "js_of_ocaml-ppx";
    propagatedBuildInputs = [
      final.js_of_ocaml
      final.ppxlib
    ];
  };

  gen_js_api = withPatches (prev.gen_js_api.overrideAttrs (old: {
    version = "1.1.7";
    src = fetchFromGitHub {
      owner = "LexiFi";
      repo = "gen_js_api";
      tag = "v1.1.7";
      hash = "sha256-84NeiaVR3aZZ7akIJnW3gqKWxR7tmJFqJBJOlj/19wY=";
    };
    propagatedBuildInputs = old.propagatedBuildInputs ++ [ final.ppxlib_jane ];
  })) patchSets.gen_js_api;

  ojs = withPatches prev.ojs patchSets.ojs;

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

  # The patch does not apply to later releases.
  sedlex = withPatches (prev.sedlex.overrideAttrs {
    version = "3.7";
    src = fetchFromGitHub {
      owner = "ocaml-community";
      repo = "sedlex";
      tag = "v3.7";
      hash = "sha256-ucqrJkzS6cVogGUf1vU8oBpSryneMBqTjzxwsOi6Egs=";
    };
  }) patchSets.sedlex;

  notty-community = (withPatches prev.notty-community patchSets.notty_community).overrideAttrs (old: {
    propagatedBuildInputs = (old.propagatedBuildInputs or [ ]) ++ [
      final.base
      final.portable
      final.portable_lockfree_htbl
      final.ppx_jane
    ];
  });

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

  base64 = withPatches prev.base64 patchSets.base64;
  ctypes = withPatches prev.ctypes patchSets.ctypes;
  digestif = withPatches prev.digestif patchSets.digestif;
  bigstringaf = withPatches prev.bigstringaf patchSets.bigstringaf;
  faraday = withPatches prev.faraday patchSets.faraday;
  angstrom = (withPatches prev.angstrom patchSets.angstrom).overrideAttrs (old: {
    propagatedBuildInputs = (old.propagatedBuildInputs or [ ]) ++ [
      final.base
      final.ppx_template
    ];
  });

  # The group-domains test needs an OxCaml built with multidomain.
  alcotest = prev.alcotest.overrideAttrs {
    doCheck = final.ocaml.multidomain or false;
  };

  # Not in the v0.18~preview.133.03 set; this is the last preview to have it.
  async_smtp = prev.async_smtp.overrideAttrs {
    version = "0.18.0-preview.130.91";
    src = fetchFromGitHub {
      owner = "janestreet";
      repo = "async_smtp";
      rev = "b973003c260085af01edf12d92d635a4d56a91d2";
      hash = "sha256-joadccft4Gbzg18XIdKjIrN4hUTwf/I7phydonZgLQI=";
    };
    propagatedBuildInputs = with final; [
      async
      async_extra
      async_inotify
      async_log
      async_sendfile
      async_shell
      async_ssl
      babel
      core_kernel
      core_unix
      email_message
      ppx_stable
      re2
      resource_cache
      sexp_macro
      streamable
      textutils
      angstrom
      base64
      cryptokit
    ];
  };

  js_of_ocaml-lwt = withJsooRoot prev.js_of_ocaml-lwt;
  js_of_ocaml-ppx_deriving_json = withJsooRoot prev.js_of_ocaml-ppx_deriving_json;
  js_of_ocaml-toplevel = withJsooRoot prev.js_of_ocaml-toplevel;
  js_of_ocaml-tyxml = withJsooRoot prev.js_of_ocaml-tyxml;
  wasm_of_ocaml-compiler = withJsooRoot prev.wasm_of_ocaml-compiler;

  cohttp_5_3 = withoutForbiddenBase prev.cohttp_5_3;

  # A test expects a closure to be garbage collected, but OxCaml allocates it
  # statically unless its argument is opaque.
  ctypes-foreign = prev.ctypes-foreign.overrideAttrs {
    postPatch = ''
      substituteInPlace tests/test-funptrs/test_funptrs.ml \
        --replace-fail '!(ref (+)) 1 in' '!(ref (+)) (Sys.opaque_identity 1) in'
    '';
  };

  ppx_deriving = prev.ppx_deriving.overrideAttrs {
    version = "6.1.1+ox";
    src = fetchFromGitHub {
      owner = "patricoferris";
      repo = "ppx_deriving";
      rev = "4cb09f54ff13e525804852190bfed8abb9267014";
      hash = "sha256-guI5zYDXKAFQMafq1EPexbU5h0HdeNVDBs/fWse1BdU=";
    };
    # The tests use Btype, which OxCaml has in compiler-libs.frontend.
    postPatch = ''
      substituteInPlace src_test/deriving/dune \
        --replace-fail compiler-libs.common compiler-libs.frontend
    '';
  };

  # The tests partially apply functions, which local_ mode rejects.
  qcheck-core = prev.qcheck-core.overrideAttrs { doCheck = false; };

  # nixpkgs' name for it.
  lru_cache = janeStreet.janestreet_lru_cache;
  inherit janeStreet;
}
// janeStreet
