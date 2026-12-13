# Jane Street's v0.18 libraries for OxCaml, pinned to the commits of
# oxcaml/opam-repository's v0.18~preview.133.03+642 set.
{
  self,
  lib,
  patchesFor,
  patchSets,
  nodejs,
  bash,
  openssl,
  zstd,
}:

with self;

{
  abstract_algebra = janePackage {
    pname = "abstract_algebra";
    rev = "c4494f49e9c21b81aa1a85e020ccd74054d29b57";
    hash = "sha256-YF7MivuY4IqmnGaSih3ajkWaEJOnPZTtmjxRlIjkz5g=";
    meta.description = "A small library describing abstract algebra concepts";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  accessor = janePackage {
    pname = "accessor";
    rev = "92e26c741384a5e955086c9ee56e3ac2ed58f251";
    hash = "sha256-WbBsImWDv4W7zwkJaWDVecx2nNumyXQRXTKp9Ry3kx4=";
    meta.description = "A library that makes it nicer to work with nested functional data structures";
    propagatedBuildInputs = [
      base
      higher_kinded
      ppx_jane
    ];
  };

  accessor_async = janePackage {
    pname = "accessor_async";
    rev = "a1d67a098f390efdb5a5014a4940fbb83bef6b08";
    hash = "sha256-3qL2HgQYSh9WxngrDkTRMugfypK9auf02hEGQZ2jZjA=";
    meta.description = "Accessors for Async types, for use with the Accessor library";
    propagatedBuildInputs = [
      accessor_core
      async_kernel
      core
      ppx_accessor
      ppx_jane
    ];
  };

  accessor_base = janePackage {
    pname = "accessor_base";
    rev = "8b492cb5f150a83e41f47644d25ea8c16ec6f153";
    hash = "sha256-DZm7CWkNggXZs27YeoKJntGnRBJpBTH/hoGAr+uH504=";
    meta.description = "Accessors for Base types, for use with the Accessor library";
    propagatedBuildInputs = [
      accessor
      base
      ppx_accessor
      ppx_jane
    ];
  };

  accessor_core = janePackage {
    pname = "accessor_core";
    rev = "af6ac593d1d311c74eca0a1febbe1dd79924dce3";
    hash = "sha256-w1ks9+qk5bGcpDuNJcyc1cewHhxsOmCJTDZ4dkZM3i4=";
    meta.description = "Accessors for Core types, for use with the Accessor library";
    propagatedBuildInputs = [
      accessor_base
      core
      ppx_accessor
      ppx_jane
      ppx_optcomp
    ];
  };

  am_running_how_js = janePackage {
    pname = "am_running_how_js";
    rev = "59c43a895d1b64b70d7a9adb026e98385810187f";
    hash = "sha256-YmE7V2c3P7lk+6Kx3cCZfddM5hZ3tRk+8l2EFpSBWJ0=";
    meta.description = "A library for determining the js_of_ocaml environment that an OCaml program is running in";
    propagatedBuildInputs = [
      core
      js_of_ocaml
      js_of_ocaml-ppx
      ppx_jane
    ];
  };

  am_running_test = janePackage {
    pname = "am_running_test";
    rev = "2ebd88491772728a1f3015821946dc802fcc6988";
    hash = "sha256-VNB/FOF0oFyBrfyLmgzRL37jo4O/SKz81pDOyQ3ZfvE=";
    meta.description = "Determine if the current process is running as part of a test";
  };

  async = janePackage {
    pname = "async";
    rev = "bc26b0d712074459253ae92d76be6b933808505d";
    hash = "sha256-v7ComlkFk5tRiRNaYJ3g5EsQKbogwzsrwZCgLC8jUl4=";
    meta.description = "Monadic concurrency library";
    doCheck = false;
    propagatedBuildInputs = [
      async_kernel
      async_log
      async_rpc_kernel
      async_unix
      core
      core_kernel
      core_unix
      ppx_expect
      ppx_jane
      textutils
    ];
  };

  async_durable = janePackage {
    pname = "async_durable";
    rev = "8ca32fff98cfc73afbcc48588df16709983d25e6";
    hash = "sha256-uBVKzECb7UCpwY/gwCB0Z94I7ajuPG4s/3sBg1Ruoj4=";
    meta.description = "Durable connections for use with async";
    propagatedBuildInputs = [
      async_kernel
      async_rpc_kernel
      core
      core_kernel
      ppx_jane
    ];
  };

  async_extra = janePackage {
    pname = "async_extra";
    rev = "c2e17bbabcd579c14beb12ee28cdbbf08d868003";
    hash = "sha256-XAeta7pYSeY/uqnEFNyj+V7VuvCePlQY41cfbpvJ2Ek=";
    meta.description = "Monadic concurrency library";
    propagatedBuildInputs = [
      async_kernel
      core
      core_kernel
      ppx_jane
    ];
  };

  async_find = janePackage {
    pname = "async_find";
    rev = "7c894a72924fe27461a15ffe53f1eb9d70bf8699";
    hash = "sha256-CooxDdeHoS8h/ujsLQmqceQl4utFAVc6e9E4Sc22jnM=";
    meta.description = "Directory traversal with Async";
    propagatedBuildInputs = [
      async
      core
      ppx_jane
    ];
  };

  async_inotify = janePackage {
    pname = "async_inotify";
    rev = "9cfae64e4457971bf0cfbafea81415885dd218ad";
    hash = "sha256-GHmBmBha+0mygaoQcB4blcBg9j29B7n9iE2fYuO8h9g=";
    meta.description = "Async wrapper for inotify";
    propagatedBuildInputs = [
      async
      async_find
      core
      core_unix
      inotify
      ppx_jane
    ];
  };

  async_interactive = janePackage {
    pname = "async_interactive";
    rev = "30027079f2038afb933350449e700c6f440e1197";
    hash = "sha256-6MKk1BrR7RgwO/7OEuLz832LElR0WCcp57KJMtfH0kM=";
    meta.description = "Utilities for building simple command-line based user interfaces";
    propagatedBuildInputs = [
      async
      core
      core_unix
      ppx_jane
      spawn
    ];
  };

  async_js = janePackage {
    pname = "async_js";
    rev = "ad81320503bfb5d750ecbaa2dd88bc9b1ebfd526";
    hash = "sha256-dukXnA7klKwZnFYyXKqQ4s/Hn1v6CrFEV9XqcuzYXaQ=";
    meta.description = "A small library that provide Async support for JavaScript platforms";
    # The cram test is written for Jane Street's internal runner.
    nativeCheckInputs = [
      js_of_ocaml-compiler
      nodejs
    ];
    postPatch = ''
      substituteInPlace unhandled-exception-test/test-unhandled-exception.t \
        --replace-fail '$TESTDIR/' ""
      echo '(cram (deps unhandled_exception_test.bc.js))' >> unhandled-exception-test/dune
    '';
    propagatedBuildInputs = [
      async_kernel
      async_rpc_kernel
      core
      js_of_ocaml
      js_of_ocaml-ppx
      ppx_expect
      ppx_jane
      uri
      uri-sexp
    ];
  };

  async_kernel = janePackage {
    pname = "async_kernel";
    rev = "8c0c62a6440000206640609d133220ecf494238d";
    hash = "sha256-ndelwFsLBDGO/Mbbx4XxnaVtBR/J9HtQk9kAR9RbKuI=";
    meta.description = "Monadic concurrency library";
    propagatedBuildInputs = [
      core
      core_kernel
      core_unix
      parsexp
      ppx_jane
      sexplib
      unique
    ];
  };

  async_log = janePackage {
    pname = "async_log";
    rev = "7f26e5b9def412425b0dac3b40a73a6b126e81aa";
    hash = "sha256-SlaGEi3LcFZBz0v83fLB3thzdBHajfqR/hmngJQ6p+8=";
    meta.description = "Logging library built on top of Async_unix";
    propagatedBuildInputs = [
      async_kernel
      async_unix
      core
      core_kernel
      core_unix
      ppx_jane
    ];
  };

  async_rpc_kernel = janePackage {
    pname = "async_rpc_kernel";
    rev = "004d5288de2cbd2e6b3b137f7419423ecfbfa1aa";
    hash = "sha256-5PrOcNJyimKlKBKO4aCGdr1ixdvaWDC6WhRZAzLI8qI=";
    meta.description = "Platform-independent core of Async RPC library";
    propagatedBuildInputs = [
      async_kernel
      bin_prot
      core
      core_extended
      core_kernel
      flexible_sexp
      pipe_with_writer_error
      ppx_jane
      ppx_stable_witness
      protocol_version_header
      sexplib
    ];
  };

  async_rpc_websocket = janePackage {
    pname = "async_rpc_websocket";
    rev = "cc9423f52d0ab3780d0ef7d4d25bc3c3b5c4dd92";
    hash = "sha256-VLp/w5wk8NMFbHgVUYHZi00cVjxh7Om9l648FCK02qM=";
    meta.description = "Library to serve and dispatch Async RPCs over websockets";
    __darwinAllowLocalNetworking = true;
    propagatedBuildInputs = [
      async
      async_rpc_kernel
      async_websocket
      cohttp-async_5_3
      cohttp_5_3
      cohttp_async_websocket
      conduit-async
      core
      ppx_jane
      uri
    ];
  };

  async_sendfile = janePackage {
    pname = "async_sendfile";
    rev = "ffa8d046c785118eae006323b066a23df8ef6632";
    hash = "sha256-W2hjqb3NtCr167BzdK4U6iQMm/7Gbr1IUJH6Q8oMd1Y=";
    meta.description = "Thin wrapper around [Linux_ext.sendfile] to send full files";
    propagatedBuildInputs = [
      async_kernel
      async_unix
      core
      core_unix
      ppx_jane
    ];
  };

  async_shell = janePackage {
    pname = "async_shell";
    rev = "7848a44df5e0fa834c0d6e7336e7c086d575d5c9";
    hash = "sha256-q3YSD1AEn7WAWcrH7ByU2SsedMDG7QHzIDBnZT/ft3M=";
    meta.description = "Shell helpers for Async";
    propagatedBuildInputs = [
      async
      core
      ppx_jane
      shell
    ];
  };

  async_ssl = janePackage {
    pname = "async_ssl";
    rev = "05863ad0f48dce9cd57f444ba8c758b846c1335b";
    hash = "sha256-YgIbNSZsiwuXjxjP1nwLZMcWQu2rTheekl7PdVnVwMQ=";
    meta.description = "An Async-pipe-based interface with OpenSSL";
    buildInputs = [
      dune-configurator
    ];
    propagatedBuildInputs = [
      async
      base
      core
      ctypes
      ctypes-foreign
      integers
      openssl
      ppx_jane
      ppx_optcomp
      stdio
    ];
  };

  async_unix = janePackage {
    pname = "async_unix";
    rev = "851550ba4dd6806ba5dde862b1821a998cd6a712";
    hash = "sha256-u06myk2whVrZqqUgiqNa1kZzS/fn8NAtSkIWGy27EgM=";
    meta.description = "Monadic concurrency library";
    propagatedBuildInputs = [
      async_kernel
      core
      core_kernel
      core_unix
      cstruct
      ppx_jane
      ppx_optcomp
      sexplib
    ];
  };

  async_websocket = janePackage {
    pname = "async_websocket";
    rev = "c64464c0aa850dad01d3db061263d1acc28bd914";
    hash = "sha256-sRWL+SM75ksRuasrTzLN4WKls7h59586lwJVfNhKF0Q=";
    meta.description = "A library that implements the websocket protocol on top of Async";
    propagatedBuildInputs = [
      async
      async_kernel
      async_rpc_kernel
      core
      core_kernel
      cryptokit
      ppx_jane
    ];
  };

  babel = janePackage {
    pname = "babel";
    rev = "1dee605ffe55e0389dd1e77a2fd0abed67f2a20d";
    hash = "sha256-8t7FYriQkEEo6p1HnV/QhFUYfab/waeOzxPq5DcBP2k=";
    meta.description = "A library for defining Rpcs that can evolve over time without breaking backward compatibility";
    propagatedBuildInputs = [
      async_kernel
      async_rpc_kernel
      core
      pipe_with_writer_error
      ppx_jane
      streamable
      tilde_f
    ];
  };

  base = janePackage {
    pname = "base";
    rev = "b83813de4fac3a666503269dcb0719c2b2744994";
    hash = "sha256-gE3bA/1YDAuhTpGm/UAlFLQflpjwS/lyJck7qlUVwLc=";
    meta.description = "Full standard library replacement for OCaml";
    propagatedBuildInputs = [
      base_stubs
      basement
      capsule0
      nonempty_list_type
      ocaml_intrinsics_kernel
      ppx_array_base
      ppx_base
      ppxlib
      ppxlib_jane
      sexplib0
    ];
  };

  base_bigstring = janePackage {
    pname = "base_bigstring";
    rev = "24913a93b0d1c537a873bc457ff5d7b3c5159642";
    hash = "sha256-ei+/me5RuqaULndSBb5l5OPjPTonGSiGQLQVryQvDgQ=";
    meta.description = "String type based on [Bigarray], for use in I/O and C-bindings";
    propagatedBuildInputs = [
      base
      int_repr
      ppx_jane
      sexplib
    ];
  };

  base_internalhash_types = janePackage {
    pname = "base_internalhash_types";
    rev = "8cfd9d5e505cbb08f2d5355a9900ad76da2b3713";
    hash = "sha256-+/N6om8C8Ql6sQ75E/o/1MLglJ4N01W+guTFLeakK4A=";
    meta.description = "Types and simple helpers for building up hash functions";
    propagatedBuildInputs = [
      basement
    ];
  };

  base_quickcheck = janePackage {
    pname = "base_quickcheck";
    rev = "8a467356a6754c8ddf3d31894805b916398cc8ca";
    hash = "sha256-0kHalPFBETkg7IVCRgC4Z0xoQGrY/m1vv5cv3jREZd0=";
    meta.description = "Randomized testing framework, designed for compatibility with Base";
    propagatedBuildInputs = [
      base
      basement
      ppx_base
      ppx_fields_conv
      ppx_helpers
      ppx_let
      ppx_portable
      ppx_sexp_message
      ppx_sexp_value
      ppx_shorthand
      ppx_template
      ppxlib
      ppxlib_jane
      splittable_random
    ];
  };

  base_stubs = janePackage {
    pname = "base_stubs";
    rev = "13173cbff7367e6c99aab16614694bdd33a84236";
    hash = "sha256-QPuy4iPeU1hMTvdcVFzDG8GumHt/bzdQKkC1F5TPlpg=";
    meta.description = "C, JavaScript, and Wasm stubs for Base";
    buildInputs = [
      dune-configurator
    ];
  };

  base_trie = janePackage {
    pname = "base_trie";
    rev = "aafdc66a3e4fba46811dfceea00fcf1d2cbf1508";
    hash = "sha256-MUE/UAEyVVKEQQjJvqAYfy95OiLvY5OpWjWRhJzVvCc=";
    meta.description = "Trie data structure library";
    propagatedBuildInputs = [
      base
      bin_prot
      core
      expect_test_helpers_base
      expect_test_helpers_core
      ppx_jane
      ppx_stable_witness
    ];
  };

  basement = janePackage {
    pname = "basement";
    rev = "16634379405defb741e903cb5011c76eb885bcb1";
    hash = "sha256-LeJk7GkLUiLeFKX26EKogJ9Ckh5ixqbwDNPyo3xJDK4=";
    meta.description = "Modules defined upstream of and reexported in Base";
    patches = patchesFor patchSets.basement;
  };

  bidirectional_map = janePackage {
    pname = "bidirectional_map";
    rev = "666dc396495799921ccb0e388d8f5e84dc086543";
    hash = "sha256-lzQHN3NNiNiYkT4njrPUNz4Ny4VX+/dR1xvNDvxumwc=";
    meta.description = "A library for bidirectional maps and multimaps";
  };

  bignum = janePackage {
    pname = "bignum";
    rev = "4aeef43d3dba99a15d01b3cb275c58361c4d23d1";
    hash = "sha256-2gFvHWm7WAzw3GHV/CR6daGb/vy1EazufzLtlyNPnPw=";
    meta.description = "Core-flavoured wrapper around zarith's arbitrary-precision rationals";
    propagatedBuildInputs = [
      core
      num
      ppx_jane
      ppx_stable_witness
      sexplib
      typerep
      zarith
      zarith_stubs_js
    ];
  };

  bin_prot = janePackage {
    pname = "bin_prot";
    rev = "fb69f2aa49e258122495f1cf9a091127d06aae20";
    hash = "sha256-2XQ23FZxLfPf/a0/wvgcrNIczy7ghXlC5LeN/VH7DPE=";
    meta.description = "A binary protocol generator";
    propagatedBuildInputs = [
      base
      basement
      ppx_compare
      ppx_custom_printf
      ppx_fields_conv
      ppx_globalize
      ppx_optcomp
      ppx_sexp_conv
      ppx_stable_witness
      ppx_template
      ppx_variants_conv
    ];
  };

  bonsai = janePackage {
    pname = "bonsai";
    rev = "4fb0fab29b46c7e96fc4cd628e339475f961aae9";
    hash = "sha256-GEua9sRKT4HsnOrI/KgpUQ7gEs9p+I+gH0lIFrffdIM=";
    meta.description = "A library for building dynamic webapps, using Js_of_ocaml";
    doCheck = false;
    propagatedBuildInputs = [
      abstract_algebra
      async_rpc_kernel
      base
      bonsai_concrete
      core
      core_kernel
      incr_map
      incremental
      ocaml-embed-file
      ppx_here
      ppx_jane
      ppx_let
      ppx_pattern_bind
      ppxlib
      ppxlib_jane
      virtual_dom
    ];
    buildInputs = [
      js_of_ocaml-ppx
    ];
  };

  bonsai_concrete = janePackage {
    pname = "bonsai_concrete";
    rev = "6e9d3d1dca094bc0b34aa5861c088e6012aae3ee";
    hash = "sha256-CLNG+drz1CLInFukCE+iRRPjTXMSZD3dS0zdD6gbQaM=";
    meta.description = "Shared dependencies of bonsai and incr_dom";
    propagatedBuildInputs = [
      core
      core_kernel
      incr_map
      incr_select
      incremental
      ppx_jane
      time_now
      virtual_dom
    ];
  };

  bonsai_term = janePackage {
    pname = "bonsai_term";
    rev = "5f9c0eb8de7d162060ca8f3598c01582fd55760a";
    hash = "sha256-4F3S5lBZC8uy+rPVPdbjxFPFy160ZY2auCtrAR+SCXc=";
    meta.description = "A library for building dynamic terminal apps, using bonsai";
    propagatedBuildInputs = [
      async
      async_log
      async_rpc_kernel
      bonsai
      bonsai_concrete
      bonsai_web
      core
      core_kernel
      notty_async
      ppx_jane
      unboxed_datatypes
      virtual_dom
    ];
    buildInputs = [
      notty-community
    ];
  };

  bonsai_web = janePackage {
    pname = "bonsai_web";
    rev = "c185cc5a1e5739ea55c398145adad381fc92301d";
    hash = "sha256-CrW1y1KukgI96YRwU7Y9tqzYdLRKPiwFia8Ia/NM1OA=";
    meta.description = "A library for building dynamic webapps, using Js_of_ocaml";
    # for css_inliner
    nativeBuildInputs = [ ppx_css ];
    propagatedBuildInputs = [
      am_running_how_js
      async_durable
      async_js
      async_kernel
      async_log
      async_rpc_kernel
      babel
      bonsai
      bonsai_concrete
      browser
      core
      core_kernel
      fastdom
      incr_dom
      js_of_ocaml
      js_of_ocaml-ppx
      ocaml-embed-file
      pending_or_error
      polling_state_rpc
      ppx_css
      ppx_diff
      ppx_jane
      streamable
      toplayer
      uri
      versioned_polling_state_rpc
      virtual_dom
    ];
  };

  browser = janePackage {
    pname = "browser";
    rev = "80a6f3e7c11866901341a35b8a684ae3e84a69c6";
    hash = "sha256-HX5WYjWN7yz/nCmKzKaHAfXloUxIkSSumAUM7SDHtzo=";
    meta.description = "A library containing bindings to web APIs";
    # The tests need Jane Street's internal binding generator.
    doCheck = false;
    propagatedBuildInputs = [
      js_of_ocaml
      js_of_ocaml-ppx
      ppxlib
      sexplib
    ];
  };

  capitalization = janePackage {
    pname = "capitalization";
    rev = "b7d9cf2b53f6391ddcdef30e274219ffabdaa571";
    hash = "sha256-F3djQZ0tgjfr+lSW7EibMZTrNGhdXxS6xbg7+7CBQDM=";
    meta.description = "Defines case conventions and functions to rename identifiers according to them";
    propagatedBuildInputs = [
      ppx_base
      ppx_helpers
      ppxlib
      sexplib0
    ];
  };

  capsule = janePackage {
    pname = "capsule";
    rev = "2a5df6c0d27c7bc527861f1c7e7c266b7fae4b93";
    hash = "sha256-PZfbvTQ3FFRzlAI/LvST7lvOdvgD0l+CYxKbTPo4P0M=";
    meta.description = "The capsule api for the OxCaml mode ecosystem";
    propagatedBuildInputs = [
      base
      capsule0
      ppx_sexp_conv
      ppx_template
    ];
  };

  capsule0 = janePackage {
    pname = "capsule0";
    rev = "17c574f0431793c7a78b42435a62d989f3845905";
    hash = "sha256-iL4UvHWivOOFIMrYdP7zS7StBO7mvWQ0zSZNfKPzxUo=";
    meta.description = "The primitive capsule api for the OxCaml mode ecosystem";
    propagatedBuildInputs = [
      basement
      ppx_template
      sexp_type
    ];
  };

  cohttp_async_websocket = janePackage {
    pname = "cohttp_async_websocket";
    rev = "839ee7a11b534183693ba650525b3dd3bf881632";
    hash = "sha256-yypjV2cGWba0bp7TR3oJ/iSSm5nbIpCWRh1M5/iYrjk=";
    meta.description = "Websocket library for use with cohttp and async";
    __darwinAllowLocalNetworking = true;
    propagatedBuildInputs = [
      async
      async_ssl
      async_websocket
      base64
      cohttp-async_5_3
      cohttp_5_3
      core
      ppx_jane
      uri
      uri-sexp
    ];
  };

  cohttp_static_handler = janePackage {
    pname = "cohttp_static_handler";
    rev = "ddf5a31d89982a4fcaf8644ac13a3cbfb6caa557";
    hash = "sha256-iW1LNhQTBbSAQpiTRxd1bgGcWsHe1xIoF+C7sm547/U=";
    meta.description = "A library for easily creating a cohttp handler for static files";
    __darwinAllowLocalNetworking = true;
    propagatedBuildInputs = [
      async
      cohttp-async_5_3
      cohttp_5_3
      core
      core_unix
      ppx_jane
      uri
      uri-sexp
    ];
  };

  command_nodejs = janePackage {
    pname = "command_nodejs";
    rev = "e7fac352fd7a1b31dd576e949a1edb698d82611d";
    hash = "sha256-y0cZpfM7v4/va1X2OOT0INcxZ8L+CJ7QntFwlQouvnE=";
    meta.description = "A library for running [Command.t]s in JS/Wasm executables running on Node";
    propagatedBuildInputs = [
      core
      core_kernel
      js_of_ocaml
      js_of_ocaml-ppx
      ppx_jane
    ];
  };

  content_security_policy = janePackage {
    pname = "content_security_policy";
    rev = "f6dca3e91863b168f89d551da55717ffe431b4c9";
    hash = "sha256-4Ru4+xLwPe4N/o/X/eEMhUD7/nJKAl/yOQm31mIDNLw=";
    meta.description = "A library for building content-security policies";
    propagatedBuildInputs = [
      base64
      core
      cryptokit
      ppx_jane
    ];
  };

  core = janePackage {
    pname = "core";
    rev = "9918bf7fca27de89eb5fd2b7e03f12a126000caa";
    hash = "sha256-B5lH1HsGRRN8BwziFGAgECgr1XmUPS6jet+OLatg4To=";
    meta.description = "Industrial strength alternative to OCaml's standard library";
    doCheck = false;
    propagatedBuildInputs = [
      am_running_test
      base
      base_bigstring
      base_quickcheck
      basement
      bin_prot
      capsule
      fieldslib
      jane-street-headers
      jst-config
      parsexp
      portable
      ppx_assert
      ppx_base
      ppx_diff
      ppx_expect
      ppx_hash
      ppx_inline_test
      ppx_jane
      ppx_optcomp
      ppx_sexp_conv
      ppx_sexp_message
      ppx_stable_witness
      sexplib
      small_numbers_shim
      splittable_random
      stdio
      string_dict
      time_now
      typerep
      univ_map
      variantslib
    ];
  };

  core_bench = janePackage {
    pname = "core_bench";
    rev = "748f0828a32c20a17fe00765ba0745a3cf4aa268";
    hash = "sha256-u+Wkjqbg394CiAijJrOs4syHO5/U2YGrdxcjXQb/Brw=";
    meta.description = "Benchmarking library";
    doCheck = false; # the cram test needs TEST_DIR, from the Jane Street build
    propagatedBuildInputs = [
      command_nodejs
      core
      core_extended
      core_kernel
      core_unix
      delimited_parsing
      js_of_ocaml-ppx
      ppx_bench
      ppx_compare
      ppx_fields_conv
      ppx_jane
      ppx_let
      ppx_optcomp
      ppx_sexp_conv
      re
      textutils
      time_now
    ];
  };

  core_extended = janePackage {
    pname = "core_extended";
    rev = "e58907e0c057eabc6a38b8d4073809e5b75feffd";
    hash = "sha256-3WlIu56DILiF5vhh7QvRsCtt8ecvGDvuONNPsX6zcYE=";
    meta.description = "Extra components that are not as closely vetted or as stable as Core";
    propagatedBuildInputs = [
      bin_prot
      core
      core_unix
      ppx_jane
      ppx_stable_witness
      re
      record_builder
      sexplib
      unboxed
    ];
  };

  core_kernel = janePackage {
    pname = "core_kernel";
    rev = "6fd0050fae9e4fb2d6621dd5bfeeb6a54a4043e6";
    hash = "sha256-7E4dvllLgYcd1kyjtQZnQ9Bcl8X/HVs2kVOGJO+FICI=";
    meta.description = "Industrial strength alternative to OCaml's standard library";
    doCheck = false;
    propagatedBuildInputs = [
      base
      bin_prot
      core
      int_repr
      parsexp
      ppx_jane
      ppx_optcomp
      ppx_sexp_conv
      ppx_stable_witness
      sexplib
      univ_map
      uopt
    ];
  };

  core_unix = janePackage {
    pname = "core_unix";
    rev = "8bb84c35f20eff20ef897500a64aedd311486df1";
    hash = "sha256-Xn/CElmaexG+uQhLgBUlrQ0UbJLmckenGC3CSVCmHcY=";
    meta.description = "Unix-specific portions of Core";
    doCheck = false;
    patchPhase = ''
      patchShebangs unix_pseudo_terminal/src/discover.sh
    '';
    propagatedBuildInputs = [
      base
      basement
      core
      core_kernel
      expect_test_helpers_core
      jane-street-headers
      jst-config
      portable_intrusive_stack
      ppx_builtin
      ppx_diff
      ppx_jane
      ppx_optcomp
      ppx_stable_witness
      sexplib
      spawn
    ];
  };

  css_values = janePackage {
    pname = "css_values";
    rev = "17bd2ecc643af3a3ebc903a11ae77eaecf565280";
    hash = "sha256-CRAKFKvjBlfKT+cqc2GK0loAUiFUsS3xDIpviT5weNE=";
    meta.description = "Typed representations of CSS values";
    propagatedBuildInputs = [
      angstrom
      core
      core_kernel
      jsonaf
      of_json
      ppx_jane
      ppx_jsonaf_conv
    ];
  };

  csvfields = janePackage {
    pname = "csvfields";
    rev = "58f5f46809dc3f664678e6e1b1c9cc5608487bbf";
    hash = "sha256-5VCj3SzbW9iEG0Q/WZ107sPSPTHnPzjS5UEU3ihFStQ=";
    meta.description = "Runtime support for ppx_xml_conv and ppx_csv_conv_deprecated";
    propagatedBuildInputs = [
      core
      num
      ppx_jane
      sexplib
    ];
  };

  dedent = janePackage {
    pname = "dedent";
    rev = "14b0af17009162bcf806f5873d24ea780ee75604";
    hash = "sha256-M1NjR8Rf7e1vl53845zWEw7gf61iq+5KPRDfa+UUYgU=";
    meta.description = "A library for improving redability of multi-line string constants in code";
    propagatedBuildInputs = [
      ppx_jane
      stdio
    ];
  };

  delimited_parsing = janePackage {
    pname = "delimited_parsing";
    rev = "03967fbdd9d167740ef5a8eb5bd7a3e02c62af5e";
    hash = "sha256-KkMv2alamWK/e6Lbdv/wgZYEMkcohPDtQ6nyZ4l2v3U=";
    meta.description = "Parsing of character (e.g., comma) separated and fixed-width values";
    propagatedBuildInputs = [
      async
      core
      core_extended
      ppx_jane
    ];
  };

  ecaml = janePackage {
    pname = "ecaml";
    rev = "b4d7cca9b3d2a1b1fa621dc6133b52ec2b70b170";
    hash = "sha256-od4EbiLhVJ6GoIqprZjxSZspioGNCqRPlCDWZhF+Jsc=";
    meta.description = "Library for writing Emacs plugin in OCaml";
    propagatedBuildInputs = [
      async
      async_kernel
      async_unix
      base
      core
      core_kernel
      core_unix
      expect_test_helpers_core
      file_path
      memtrace
      ppx_expect
      ppx_jane
      sexp_pretty
      sexplib
      uutf
    ];
  };

  email_message = janePackage {
    pname = "email_message";
    rev = "152b17a193c13f0102be712e759a9c27c96cbded";
    hash = "sha256-gbgZp8SLhVFc8EC/DGnOB4xENRn1XA0entGm9SSAsHo=";
    meta.description = "E-mail message parser";
    propagatedBuildInputs = [
      angstrom
      async
      base64
      core
      core_kernel
      core_unix
      cryptokit
      magic-mime
      ppx_jane
      ppx_stable_witness
      re2
    ];
  };

  env_config = janePackage {
    pname = "env_config";
    rev = "451632646eaec33bf63802c892c3b250b9051839";
    hash = "sha256-6m/57mHTfooQL1Jd8HK1hqpXAHNrGf9ARaU2v/HHDwo=";
    meta.description = "Helper library for retrieving configuration from an environment variable";
    propagatedBuildInputs = [
      async_kernel
      async_log
      async_unix
      core
      core_unix
      ppx_jane
    ];
  };

  expect_test_helpers_async = janePackage {
    pname = "expect_test_helpers_async";
    rev = "8182d50e5e43eb65ba824c30803b24a510894d92";
    hash = "sha256-BDNei0xYhRxAnBr91HF8B1g5XJZ656WNy6VSQPDEQBs=";
    meta.description = "Async helpers for writing expectation tests";
    propagatedBuildInputs = [
      async
      core
      core_unix
      expect_test_helpers_core
      ppx_jane
    ];
  };

  expect_test_helpers_base = janePackage {
    pname = "expect_test_helpers_base";
    rev = "177d66e9b9eff8c3afa71af8f7f512ae7f7f1928";
    hash = "sha256-cm1G8vS3eEZOgihN9e+Xn+/EwMB7EkCce8Kapfnrllg=";
    meta.description = "Helpers for writing expectation tests";
    propagatedBuildInputs = [
      base
      base_quickcheck
      portable
      ppx_jane
      re
      sexp_pretty
      stdio
    ];
  };

  expect_test_helpers_core = janePackage {
    pname = "expect_test_helpers_core";
    rev = "4509deec94ed8e0e8fe149dde446c1c1ba460eaf";
    hash = "sha256-eFDrAqctaadku5NMa3IZCMmJqvXRcH3ndg1LEN0OZ8Q=";
    meta.description = "Helpers for writing expectation tests";
    propagatedBuildInputs = [
      core
      expect_test_helpers_base
      ppx_jane
      re
    ];
  };

  fastdom = janePackage {
    pname = "fastdom";
    rev = "1ad08a911e26daf9ea7e490fcad830ffc7aa01c6";
    hash = "sha256-JCK6wct6jKDCMYuz7yqvvCnnJZ0ETEYUNQ5SnaZc1G8=";
    meta.description = "A library that enables batching reads and writes in a way that prevents layout thrashing in the web";
    propagatedBuildInputs = [
      core
      core_kernel
      ppx_jane
    ];
  };

  fieldslib = janePackage {
    pname = "fieldslib";
    rev = "1ade082757c2499ed7bb391233f57c7e326ddbed";
    hash = "sha256-9aEzlGZANz687scK/fv3CoQbO3V1y38xr/NY2hfjJ9U=";
    meta.description = "Syntax extension to define first class values representing record fields, to get and set record fields, iterate and fold over all fields of a record and create new record values";
    propagatedBuildInputs = [
      base
    ];
  };

  file_path = janePackage {
    pname = "file_path";
    rev = "27abcffa06b0f117deb39817958730500ab737a6";
    hash = "sha256-JDSWSYbpRbYI9AJ6qUzDY+OP2ou45fgHgIefmwCiODk=";
    meta.description = "A library for typed manipulation of UNIX-style file paths";
    propagatedBuildInputs = [
      core
      ppx_jane
      ppx_stable_witness
    ];
  };

  filesystem = janePackage {
    pname = "filesystem";
    rev = "1f9e19cd97a2443d53e593c2fb104578db0b003f";
    hash = "sha256-Q3zOIA6IMbpKSieS4ESRWZ+2ldXOciAVDen9fjPeuBM=";
    meta.description = "A library for filesystem operations with the file_path library";
    propagatedBuildInputs = [
      async_kernel
      async_log
      async_unix
      basement
      core
      core_unix
      file_path
      ppx_jane
    ];
  };

  flexible_sexp = janePackage {
    pname = "flexible_sexp";
    rev = "baceee0f8c1764bbae26f89c348f98d3f0193019";
    hash = "sha256-xbhcIEwfc8VxljcykEcZZctrP8JmhkQy2sS/qO+j6rY=";
    meta.description = "A library for creating stable sexp serialization with forward compatibility";
    propagatedBuildInputs = [
      basement
      core
      ppx_jane
      string_dict
    ];
  };

  float_array = janePackage {
    pname = "float_array";
    rev = "a540a023c7a13c307e5171739d6566987920b002";
    hash = "sha256-xCdBSfc0n4c0pIyjC1YUhOy8kziJ8Rfdc3O5pikk5nE=";
    meta.description = "Mutable vector of floats with efficient operations";
    propagatedBuildInputs = [
      bin_prot
      core
      ppx_jane
    ];
  };

  fuzzy_match = janePackage {
    pname = "fuzzy_match";
    rev = "40ca81294d6910d245ee640c5a4f780dd20038c2";
    hash = "sha256-zhBPLZVZ+YfvjSZp09qU4QoHkPWIHRsqIYtbuoouses=";
    meta.description = "Libraries for fuzzy string matching";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  fzf = janePackage {
    pname = "fzf";
    rev = "155d46ef3e39febe401e6e6136fed5d35cd573ee";
    hash = "sha256-OmHMvB1oxo86CAaZueEDhGqAHCyqktiVuLEXSZjJjM0=";
    meta.description = "A library for running the fzf command line tool";
    propagatedBuildInputs = [
      async
      core
      core_kernel
      core_unix
      ppx_jane
    ];
  };

  hex_encode = janePackage {
    pname = "hex_encode";
    rev = "a02ea1dd9c90cbe5541a3838e07e56706079e80e";
    hash = "sha256-tjMTDxI8FIBLE6Nuo1xUqXrrt2xVLZPa130lPDqnYGk=";
    meta.description = "Hexadecimal encoding library";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  higher_kinded = janePackage {
    pname = "higher_kinded";
    rev = "061334a47ac724d023e111fffbe7183cef87516e";
    hash = "sha256-QNJEJ3xoy5y5Hm7Zl5a8VBJoE+RLuOTV7Nln1dcpwWI=";
    meta.description = "A library with an encoding of higher kinded types in OCaml";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  incr_dom = janePackage {
    pname = "incr_dom";
    rev = "706984101be1e0576499b9a7ade0af358c1a1751";
    hash = "sha256-lMYcD5vBoVCBC8Jp4gcwhl7lAkR5cibRz/2/q4ZoXIY=";
    meta.description = "A library for building dynamic webapps, using Js_of_ocaml";
    propagatedBuildInputs = [
      async_js
      async_kernel
      bonsai_concrete
      core
      fastdom
      js_of_ocaml
      js_of_ocaml-ppx
      ppx_jane
      virtual_dom
    ];
  };

  incr_map = janePackage {
    pname = "incr_map";
    rev = "3735ae14020483468aea457381e7b22b25d27b39";
    hash = "sha256-VJrLUCsF71NTKJT4NFBqJHPa2GLNxXAsWjAECdmIzWk=";
    meta.description = "Helpers for incremental operations on map like data structures";
    propagatedBuildInputs = [
      abstract_algebra
      bignum
      core
      incremental
      legacy_diffable
      ppx_diff
      ppx_jane
      ppx_pattern_bind
      ppx_stable_witness
      streamable
    ];
  };

  incr_select = janePackage {
    pname = "incr_select";
    rev = "d62c3a527fdf2fd6f9c534435af4412cc3213479";
    hash = "sha256-KwXC73j6rNgHP9bkL12gkzahjOzC/2pQNpVy7hDHeco=";
    meta.description = "Handling of large set of incremental outputs from a single input";
    propagatedBuildInputs = [
      core
      incremental
      ppx_jane
    ];
  };

  incremental = janePackage {
    pname = "incremental";
    rev = "c05bf35c19095235c1317585f007d005a78cd723";
    hash = "sha256-TxPENmaQr1/mgwdWn0PdaxoSKRWv7GsxjZHbNuVuQQY=";
    meta.description = "Library for incremental computations";
    patches = patchesFor patchSets.incremental;
    postPatch = "patchShebangs src-debug/generate_debug_lib.sh";
    propagatedBuildInputs = [
      core
      core_kernel
      janestreet_lru_cache
      ppx_jane
      ppx_optcomp
      textutils_kernel
    ];
  };

  indentation_buffer = janePackage {
    pname = "indentation_buffer";
    rev = "51983f99f80b7df7cfadfe397b1f0e8a7686157c";
    hash = "sha256-IkyeJciQVWSTYEsIi9uyXIB3AaZfdOxxVYCzYMHpZQE=";
    meta.description = "A library for building strings with indentation";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  int_repr = janePackage {
    pname = "int_repr";
    rev = "9c75c7fcb56388a202c345832dde4c5a2ca33fc6";
    hash = "sha256-aXDJooqq097LSEHM+UAPHStlBNT17JaYtLFrfmUKN+s=";
    meta.description = "Integers of various widths";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  jane_rope = janePackage {
    pname = "jane_rope";
    rev = "d15fe5463d0f74e8fd7c213623f98f4657bb5a49";
    hash = "sha256-aMiPmGsfQq74Jz4AAblvngzDqkFzggymXk2u3cYcqZc=";
    meta.description = "String representation with cheap concatenation";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  jane-street-headers = janePackage {
    pname = "jane-street-headers";
    rev = "f9495480c1c13cacd6adf610395607c31ef2b32c";
    hash = "sha256-9LQB9XR26fxM+9QB8myfiWvHR4XPzU/GBwo4vtw5hXU=";
    meta.description = "Jane Street C header files";
  };

  janestreet_cpuid = janePackage {
    pname = "janestreet_cpuid";
    rev = "92f3a90becf9c5147101265ff00aae933b49aaf1";
    hash = "sha256-IQSyzk9M3eFbxkQe/lKxUUGh5AzMAv3tQGYyVQs9HyM=";
    meta.description = "A library for parsing CPU capabilities out of the `cpuid` instruction";
    propagatedBuildInputs = [
      core
      core_kernel
      ppx_jane
    ];
  };

  janestreet_lru_cache = janePackage {
    pname = "janestreet_lru_cache";
    rev = "42375d457f79cd4d65745c7a91dc3a5f32ad3097";
    hash = "sha256-dSCHabmKQgaPFWfsnFRxwMCp4ERuprg8dnHMOMD+TrM=";
    meta.description = "An LRU Cache implementation";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  js_of_ocaml_patches = janePackage {
    pname = "js_of_ocaml_patches";
    rev = "10115179f6b7f9758f85b7d686fb195a3bdde1b7";
    hash = "sha256-kIYvP6QvITJbxvSUxVt2gRLYwlnVnn9xN8iLls9eyJI=";
    meta.description = "Additions to js_of_ocaml's standard library that are required by Jane Street libraries";
    propagatedBuildInputs = [
      js_of_ocaml
      js_of_ocaml-ppx
    ];
  };

  jsonaf = janePackage {
    pname = "jsonaf";
    rev = "b666b142ffe04c4affa5ee6a06af41c7b3308efe";
    hash = "sha256-jKsbDie/zflRz8BE7BXJW7yM/+OaLyebSZlLUcdgqk0=";
    meta.description = "A library for parsing, manipulating, and serializing data structured as JSON";
    propagatedBuildInputs = [
      angstrom
      base
      basement
      bigstringaf
      faraday
      ppx_jane
    ];
  };

  jst-config = janePackage {
    pname = "jst-config";
    rev = "71056c2cb4726c8489952b92bbf756bf805068d7";
    hash = "sha256-b+ms0YEVxHOfhP5cm5LjU47rZC9PzKr683KK+sa6g18=";
    meta.description = "Compile-time configuration for Jane Street libraries";
    propagatedBuildInputs = [
      base
      ppx_assert
    ];
    buildInputs = [
      dune-configurator
    ];
  };

  legacy_diffable = janePackage {
    pname = "legacy_diffable";
    rev = "e13041edb1596dd70178cf711e6ed2997e209ede";
    hash = "sha256-sm67rcq3/RaSsp4kPzt1gOEppxXU1nEZV9/YiVXJosE=";
    meta.description = "An interface for diffs";
    propagatedBuildInputs = [
      core
      ppx_jane
      stored_reversed
      streamable
    ];
  };

  man_in_the_middle_debugger = janePackage {
    pname = "man_in_the_middle_debugger";
    rev = "c08f9e7e6d7b386db0f2a193c71a606fd518e077";
    hash = "sha256-xeR7a3vLAmkksxXcRmcaMYDdVHdzECOlFAHiju06fUc=";
    meta.description = "Man-in-the-middle debugging library";
    propagatedBuildInputs = [
      angstrom
      angstrom-async
      async
      core
      ppx_jane
    ];
  };

  memtrace = janePackage {
    pname = "memtrace";
    rev = "77ddc1fa6df1afa6d352149bcc72406f679687b3";
    hash = "sha256-SUfMO6OuNGZEvTkGF+dVMWCL6ZcFjQlArH/R2fs1QCU=";
    meta.description = "Streaming client for Memprof";
    checkInputs = [ ppx_jane ];
  };

  n_ary = janePackage {
    pname = "n_ary";
    rev = "471f3dd06f4466de80c0c4ce64878a10cc9fefa1";
    hash = "sha256-f02P2EuqG3/bbe2oASBAiYcf+b0HvoY+bZKPnK7LyrY=";
    meta.description = "A library for N-ary datatypes and operations";
    propagatedBuildInputs = [
      base
      expect_test_helpers_base
      ppx_compare
      ppx_enumerate
      ppx_hash
      ppx_jane
      ppx_sexp_conv
      ppx_sexp_message
      ppx_string
      stdio
    ];
  };

  nonempty_list_type = janePackage {
    pname = "nonempty_list_type";
    rev = "dfc5f5f76cf9a629518e1d3945392c344a869874";
    hash = "sha256-b3lr8l6RdES/Zgi+7Cnr2glddMr9e7xt/divJmYoVMA=";
    meta.description = "Underlying type of `Base.Nonempty_list.t`";
  };

  notty_async = janePackage {
    pname = "notty_async";
    rev = "de5fba79a731a270561b731a98506951f25319fa";
    hash = "sha256-c6sf9Nf0QNLD2sbTv/vKVUzKliakSGbe/oHGRkSB4xY=";
    meta.description = "An Async driver for Notty";
    propagatedBuildInputs = [
      async
      core_unix
      notty-community
      ppx_jane
    ];
  };

  numeric_string = janePackage {
    pname = "numeric_string";
    rev = "ec3b62e82a578428bdd2d55ded542adc01c5df79";
    hash = "sha256-Et4PgJBKixhBGlOe/MHh9fqB8hUGXQbnKhxQ9AJEVMw=";
    meta.description = "A comparison function for strings that sorts numeric fragments of strings according to their numeric value, so that e.g. \"abc2\" < \"abc10\"";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  ocaml-embed-file = janePackage {
    pname = "ocaml-embed-file";
    rev = "02a9f7589c2bc5794eb7923b56759472dffb4e8c";
    hash = "sha256-9fkZTqWcvdcjA2SDmN2J+4Y556Rgz8oddVKWS8OAeno=";
    meta.description = "Files contents as module constants";
    propagatedBuildInputs = [
      async
      async_kernel
      async_unix
      core
      core_unix
      ppx_jane
    ];
  };

  ocaml_intrinsics = janePackage {
    pname = "ocaml_intrinsics";
    rev = "528caad5620d875626a8d6c6f45066cc8c46d995";
    hash = "sha256-dRiqHXqL+Y1v4ld04spZToAS3EX0LRhdE3zy0/ysFik=";
    meta.description = "Intrinsics";
    propagatedBuildInputs = [
      basement
      ocaml-compiler-libs
      ocaml_intrinsics_kernel
      ppx_builtin
    ];
  };

  ocaml_intrinsics_kernel = janePackage {
    pname = "ocaml_intrinsics_kernel";
    rev = "0eec8a41158e7f1a8efe07cc95286e1ada1fb96d";
    hash = "sha256-q4m9+5FK9Xq0GlyRd7RITXAYnLzvsE5uGgA1e8SA+uc=";
    meta.description = "Intrinsics";
    propagatedBuildInputs = [
      basement
    ];
  };

  ocaml_openapi_generator = janePackage {
    pname = "ocaml_openapi_generator";
    rev = "7882d74cbe3dd2812b3a029c91a7c22e6a1c535d";
    hash = "sha256-mtVMKgspjbsR/wwdn6W5Ox4L4627QOgtT2Tb4D0e5Rc=";
    meta.description = "An OpenAPI 3 to OCaml client generator";
    nativeBuildInputs = [ ocaml-embed-file ];
    propagatedBuildInputs = [
      async
      async_interactive
      base
      capitalization
      core
      core_kernel
      core_unix
      file_path
      httpaf
      jingoo
      jsonaf
      ocaml-embed-file
      ppx_derive_at_runtime
      ppx_jane
      ppx_jsonaf_conv
      ppxlib
      roundtrippable_command_param
      uri
    ];
  };

  of_json = janePackage {
    pname = "of_json";
    rev = "84737c0b853e57f046fce1d66f0356e613bf43ce";
    hash = "sha256-Tkz5N75ss16Sl9X3euGyZR1CMtiLqar3Dvq4+oyyyrA=";
    meta.description = "A friendly applicative interface for Jsonaf";
    propagatedBuildInputs = [
      core
      core_extended
      jsonaf
      ppx_jane
    ];
  };

  ordinal_abbreviation = janePackage {
    pname = "ordinal_abbreviation";
    rev = "b3354ac5d62b7ffb8372c9813b452a4e97ccaff5";
    hash = "sha256-y5Hy7tkaq5xunIT5C7hHC9tYvMkBz6na4E8Rqyn1hM8=";
    meta.description = "A minimal library for generating ordinal names of integers";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  parsexp = janePackage {
    pname = "parsexp";
    rev = "5222f225732a291e86d98944351be60f53d082e3";
    hash = "sha256-+O/bjFOmQCkEcr25OQ8XaH7NezocHHEtjIqVSPySmO8=";
    meta.description = "S-expression parsing library";
    propagatedBuildInputs = [
      basement
      capsule0
      ppx_js_style
      ppx_sexp_conv
      sexplib0
      unique
    ];
  };

  parsexp_prefix = janePackage {
    pname = "parsexp_prefix";
    rev = "ee7b228eb605db138883f0145c1b79a14187f3bc";
    hash = "sha256-k75FAelOW1n5vBl1HmVexs+Pej+be/+TdhdbXzn7Nes=";
    meta.description = "S-expression prefix parsing library";
    propagatedBuildInputs = [
      parsexp
      parsexp_symbolic_automaton
      ppx_compare
      ppx_enumerate
      ppx_hash
      ppx_js_style
      ppx_sexp_conv
      ppx_template
      ppx_variants_conv
      sexplib0
    ];
  };

  parsexp_symbolic_automaton = janePackage {
    pname = "parsexp_symbolic_automaton";
    rev = "e3048a479cc385d28b865afbe378c19f016c8692";
    hash = "sha256-QT2EVCWrMTAva7K3zzs0ThfSNmT3NBb3uWZaOG3kyQ4=";
    meta.description = "S-expression symbolic automaton library";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  patdiff = janePackage {
    pname = "patdiff";
    rev = "9dad06d6b10d21fb75f43ce962a5ae4fa4153d57";
    hash = "sha256-kR6Qvk1nMTQuTQY2RI8GCrMShGxn/Nxzgly1Bu7Etpg=";
    meta.description = "File Diff using the Patience Diff algorithm";
    # The cram tests need visible_colors, which is not public.
    doCheck = false;
    # patdiff-git-wrapper's shebang.
    buildInputs = [ bash ];
    propagatedBuildInputs = [
      angstrom
      base
      core
      core_extended
      core_kernel
      core_unix
      expect_test_helpers_base
      patience_diff
      ppx_jane
      re
      uucp
    ];
  };

  patience_diff = janePackage {
    pname = "patience_diff";
    rev = "1132250684f2846501d3c38e4613085b50d02fe6";
    hash = "sha256-RVnqm7c5VcR1CAjUbrPbHq/MeIVsCxeNKNyMCoZSN+A=";
    meta.description = "Diff library using Bram Cohen's patience diff algorithm";
    propagatedBuildInputs = [
      base
      core
      ppx_jane
    ];
  };

  pending_or_error = janePackage {
    pname = "pending_or_error";
    rev = "5e6d31576ccb36aeee0ae2097666d3b8bff8cb0b";
    hash = "sha256-UXF1ScbSUizlSBSulwHQrIcx0nqauRnGXmFG9wUKVsI=";
    meta.description = "A type useful for representing asynchronous results";
    propagatedBuildInputs = [
      core
      ppx_diff
      ppx_jane
    ];
  };

  pipe_with_writer_error = janePackage {
    pname = "pipe_with_writer_error";
    rev = "3011b34bf24ed0bd9bdd90459d0f7469d239601f";
    hash = "sha256-znN+GB3v1n1sJkznrRng9KYecdfDJ637de+7bFW4xIM=";
    meta.description = "Pipe that forces readers to consider errors from writers while reading";
    propagatedBuildInputs = [
      async_kernel
      core
      ppx_jane
    ];
  };

  polling_state_rpc = janePackage {
    pname = "polling_state_rpc";
    rev = "0918932e24d15645fc42f4cb2d7adaeccba48ede";
    hash = "sha256-gEagenvODD0XEf9jbjgrrHMHbn1Ps6VjEWXrA/StoqY=";
    meta.description = "An RPC which tracks state on the client and server so it only needs to send diffs across the wire";
    propagatedBuildInputs = [
      async_kernel
      async_rpc_kernel
      babel
      core
      core_kernel
      ppx_diff
      ppx_jane
    ];
  };

  portable = janePackage {
    pname = "portable";
    rev = "ef057cde58d3a28525fcd92f956d2c834aeecc77";
    hash = "sha256-RWckgPYecCys2fy0ZuPiv5I97UGuaBNT+aAAIM/ZiRU=";
    meta.description = "Library for parallel programming in OCaml and OxCaml";
    propagatedBuildInputs = [
      base
      base_quickcheck
      basement
      capsule
      ppx_compare
      ppx_sexp_conv
      ppx_shorthand
      ppx_template
    ];
  };

  portable_intrusive_stack = janePackage {
    pname = "portable_intrusive_stack";
    rev = "bc9fdd5bc988c95f0628499c40526cb867e32ef2";
    hash = "sha256-3ePRRVNXYOpQcZ/9DjnC2xsyqqxZ7OLry1x6xUvDTC4=";
    meta.description = "Multicore-safe stack storing next-pointer intrusively in nodes";
    propagatedBuildInputs = [
      base
      portable
      ppx_jane
    ];
  };

  portable_lockfree_htbl = janePackage {
    pname = "portable_lockfree_htbl";
    rev = "fc1c7c9a4bae53159ecf95b3a333373d7ebd3a0f";
    hash = "sha256-q1pvvxH9zm3PqEIgxeQgQSd8X/eqOx5pVQBV4gMc10o=";
    meta.description = "Portable lock-free hash table for OxCaml";
    propagatedBuildInputs = [
      base
      basement
      portable
      ppx_jane
    ];
  };

  posixat = janePackage {
    pname = "posixat";
    rev = "67e7c36d89b9d370618863bd357e9ac9de788339";
    hash = "sha256-bQ9IsY7Edz2L0NUkdqYsEd7vruqnvLDCPy84ymcT04g=";
    meta.description = "Bindings to the posix *at functions";
    patches = patchesFor patchSets.posixat;
    propagatedBuildInputs = [
      base
      ppx_optcomp
      ppx_sexp_conv
    ];
  };

  ppx_accessor = janePackage {
    pname = "ppx_accessor";
    rev = "1e8e81a7955bf8907f5c445a5757af4b0df733ef";
    hash = "sha256-Us5VLUMQcarbpjcqmsJjZGJWPXpMm7ivGyWMXcnjcn4=";
    meta.description = "[@@deriving] plugin to generate accessors for use with the Accessor libraries";
    propagatedBuildInputs = [
      accessor
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_array_base = janePackage {
    pname = "ppx_array_base";
    rev = "98e24a8ceeee21e1cf300a3556242dcc03c3a71f";
    hash = "sha256-X2/VchCH8kTS0Ena/jHp3CUaZ/oU2Tu4C3kr+PWLLQ8=";
    meta.description = "Defines array functions used in [Base.Array]";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_assert = janePackage {
    pname = "ppx_assert";
    rev = "704e1de5939cfd226ca3ad0cc23ba7292375ac5c";
    hash = "sha256-Ho9Xti3Jkdv2bEA9MorP1muwJB38r7a380UUqrx4qe8=";
    meta.description = "Assert-like extension nodes that raise useful errors on failure";
    doCheck = false;
    propagatedBuildInputs = [
      basement
      ppx_compare
      ppx_here
      ppx_sexp_conv
      ppx_template
      ppxlib
      ppxlib_jane
      sexplib0
    ];
  };

  ppx_base = janePackage {
    pname = "ppx_base";
    rev = "a13eea2fb6af92cce917b7867e305a57cc7ae737";
    hash = "sha256-iNx7lqlNS6XAnVhQhoPCct6OWXk9UT3ZT26pqr47qt4=";
    meta.description = "Base set of ppx rewriters";
    propagatedBuildInputs = [
      ppx_compare
      ppx_enumerate
      ppx_globalize
      ppx_hash
      ppx_sexp_conv
      ppx_shorthand
      ppx_template
      ppxlib
    ];
  };

  ppx_bench = janePackage {
    pname = "ppx_bench";
    rev = "28f4b896bdba07b0181759b7e5189e69bf315d0d";
    hash = "sha256-12xe3a30s2YHiJUTbYQNhfeemK2QH7HLq38MRJsjLpc=";
    meta.description = "Syntax extension for writing in-line benchmarks in ocaml code";
    propagatedBuildInputs = [
      ppx_inline_test
      ppxlib
    ];
  };

  ppx_bin_prot = janePackage {
    pname = "ppx_bin_prot";
    rev = "d2c5501c2bd866f07c1614c8117045e17771c2f8";
    hash = "sha256-08SkZMo/VpUT5w2xUrsle6E9D6S4LaynT/iqTF0Ze9M=";
    meta.description = "Generation of bin_prot readers and writers from types";
    doCheck = false;
    propagatedBuildInputs = [
      basement
      bin_prot
      ppx_helpers
      ppx_here
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_box = janePackage {
    pname = "ppx_box";
    rev = "4ec3b550bf9c79963bd7d404418c59ac6e04ea16";
    hash = "sha256-1SM0KcaTFVpyyxn/gy0mtL2XpftDpTgLrt/yhA3hQ6M=";
    meta.description = "Boxes and unboxes product types";
    propagatedBuildInputs = [
      ppx_helpers
      ppx_shorthand
      ppx_template
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_builtin = janePackage {
    pname = "ppx_builtin";
    rev = "07e3874c90515a6686b4915cabdc55f7c3d27c7a";
    hash = "sha256-tWgdhdm4bSwaf954jwAaRz3BhOlg9ReCOpD6klqv/iU=";
    meta.description = "Elides unsupported [@@builtin] attributes";
    propagatedBuildInputs = [
      ocaml-compiler-libs
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_compare = janePackage {
    pname = "ppx_compare";
    rev = "3ab57b7bbad63daeeac804253f911d4dc3f16d10";
    hash = "sha256-kcUcw0uHjScD4Pi5Csd1rzTZPgAZ6rV1H8RTdys3i6s=";
    meta.description = "Generation of comparison functions from types";
    propagatedBuildInputs = [
      basement
      ppx_helpers
      ppx_shorthand
      ppx_template
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_conv_func = janePackage {
    pname = "ppx_conv_func";
    rev = "9c67e392ade18f248cbc087bfb40f32de9bee486";
    hash = "sha256-CdvJCx6tczlNQNMJbHSmpp2+XutPZFNoiA6zJyysslk=";
    meta.description = "Deprecated";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_css = janePackage {
    pname = "ppx_css";
    rev = "14abfe29225236b5ec41e8b272ded5348eb33537";
    hash = "sha256-58VA+Sgj+Yo7dHpQkS/u4b8ZXi/6jLrt8KX9ZBvLdSQ=";
    meta.description = "A ppx that takes in css strings and produces a module for accessing the unique names defined within";
    propagatedBuildInputs = [
      am_running_how_js
      core
      core_kernel
      core_unix
      css_values
      file_path
      filesystem
      js_of_ocaml
      js_of_ocaml-ppx
      ocaml-compiler-libs
      ocamlgraph
      ppx_here
      ppx_jane
      ppx_let
      ppx_module_timer
      ppx_sexp_conv
      ppx_string
      ppxlib
      ppxlib_jane
      sedlex
      virtual_dom
    ];
  };

  ppx_csv_conv = janePackage {
    pname = "ppx_csv_conv";
    rev = "a5f15e1f03d28790945d31d360acd01c1a73d3b4";
    hash = "sha256-V+b/tnvvRrJa42NBdBGoAD/qM31LQf64Mprc05fO1pw=";
    meta.description = "Generate functions to read/write records in csv format";
    propagatedBuildInputs = [
      base
      csvfields
      ppx_conv_func
      ppx_fields_conv
      ppxlib
    ];
  };

  ppx_custom_printf = janePackage {
    pname = "ppx_custom_printf";
    rev = "d88aa7159fd0c6e71dd56a5e222ecbee7dbe2462";
    hash = "sha256-xeiNqq1HKtibSCODZIE/zmThVybB33UhsGUpZkqcaHY=";
    meta.description = "Printf-style format-strings for user-defined string conversion";
    propagatedBuildInputs = [
      ppx_helpers
      ppx_sexp_conv
      ppxlib
    ];
  };

  ppx_debug_assert = janePackage {
    pname = "ppx_debug_assert";
    rev = "00ff4e2d86cac1d2460413a72bd518cd05475f3a";
    hash = "sha256-y1e5eYNdZipk8uXuiMiRCRo78ZZD2Z5XZRGiCjby6bM=";
    meta.description = "Ppx for debug assertions";
    propagatedBuildInputs = [
      ppxlib
    ];
  };

  ppx_demo = janePackage {
    pname = "ppx_demo";
    rev = "7f894d4fcc9ec94c0a225fb15995e5547c2321bf";
    hash = "sha256-y/7WvL/31U/wHSkC7SgilAvPEtMU9tw5bSycV3/4hVI=";
    meta.description = "PPX that exposes the source code string of an expression/module structure";
    propagatedBuildInputs = [
      base
      core
      dedent
      expect_test_helpers_core
      ppx_here
      ppx_jane
      ppx_module_timer
      ppxlib
      ppxlib_jane
      re
    ];
  };

  ppx_derive_at_runtime = janePackage {
    pname = "ppx_derive_at_runtime";
    rev = "72585404b0a6db83435a06dbd7f1d5b0f02b342a";
    hash = "sha256-xSI0xkjfJQ0kTsn/t8rsYxmTxmDFXxdJlrZn+DLOvVY=";
    meta.description = "Define a new ppx deriver by naming a runtime module";
    propagatedBuildInputs = [
      base
      expect_test_helpers_base
      ppx_helpers
      ppx_here
      ppx_jane
      ppx_template
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_diff = janePackage {
    pname = "ppx_diff";
    rev = "03743b0911753c045f4f1615c2e9b085b2442112";
    hash = "sha256-UGZ8YViE8T16puwsR8Qzd2JYxAASJC23nXhQlMCj6To=";
    meta.description = "A PPX rewriter that generates the implementation of [Ldiffable.S]";
    propagatedBuildInputs = [
      base
      ppx_compare
      ppx_enumerate
      ppx_helpers
      ppx_jane
      ppx_stable_witness
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_disable_unused_warnings = janePackage {
    pname = "ppx_disable_unused_warnings";
    rev = "f16ce47efe9f1f2d561b7395877bae6620c23ee2";
    hash = "sha256-UitMfhUVonlwmwQJe2yZKnlSFo34Swsw9Qj6In4gF5E=";
    meta.description = "Expands [@disable_unused_warnings] into [@warning \"-20-26-32-33-34-35-36-37-38-39-60-66-67\"]";
    propagatedBuildInputs = [
      ppxlib
    ];
  };

  ppx_embed_file = janePackage {
    pname = "ppx_embed_file";
    rev = "d739dddfb0b4dc12ed86be6186cfd99e8d96b298";
    hash = "sha256-Fx5ss5+1/xtcmc/UlYCjmgMpDzOX8GdMzcg/yQO8XDg=";
    meta.description = "A PPX that allows embedding files directly into executables/libraries as strings or bytes";
    propagatedBuildInputs = [
      ppxlib
    ];
  };

  ppx_enumerate = janePackage {
    pname = "ppx_enumerate";
    rev = "493768ddd07b24331aa52a383a40b7eeb78313df";
    hash = "sha256-2tw0NnLah5x78Jg6HP2FDkfMaGz4WkWUB1EefPrfwvc=";
    meta.description = "Generate a list containing all values of a finite type";
    propagatedBuildInputs = [
      basement
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_expect = janePackage {
    pname = "ppx_expect";
    rev = "7c0fb435bc69e1c11b1c65172592f008095e86e6";
    hash = "sha256-4/VNWewfNjyRbm/Ex5NlJJRUWeE9AJsbqQBTlkqHKkk=";
    meta.description = "Cram like framework for OCaml";
    doCheck = false;
    propagatedBuildInputs = [
      base
      capsule
      portable
      ppx_fuelproof
      ppx_helpers
      ppx_here
      ppx_inline_test
      ppxlib
      stdio
    ];
  };

  ppx_fields_conv = janePackage {
    pname = "ppx_fields_conv";
    rev = "026dea75ee282b17fa3ea4a0139460d360b3ca37";
    hash = "sha256-kCL/FJk1CNs9ElI3Tfvidym/dNlkMY5xcFDAFk86hOs=";
    meta.description = "Generation of accessor and iteration functions for ocaml records";
    propagatedBuildInputs = [
      fieldslib
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_fixed_literal = janePackage {
    pname = "ppx_fixed_literal";
    rev = "05366cf2d4af268a765b1aa87cf4fbc4777ca57c";
    hash = "sha256-cRiXh8QOXj4L/KvrtroLUHVov+54kHKBnWIdmKRB3L4=";
    meta.description = "Simpler notation for fixed point literals";
    doCheck = false;
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
    ];
  };

  ppx_fuelproof = janePackage {
    pname = "ppx_fuelproof";
    rev = "9ac9fc1fd672bc667b4b46ca8a3a6eb52b31f4da";
    hash = "sha256-tAWIVJUxD1n3CQBsZyylPDpKKylqLNaWauaHqXlKKYE=";
    meta.description = "Get better error messages and improve mode crossing for types";
    propagatedBuildInputs = [
      basement
      ppx_compare
      ppx_helpers
      ppx_let
      ppx_sexp_conv
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_globalize = janePackage {
    pname = "ppx_globalize";
    rev = "9692556674ed75c8a0c40e654fa768aea2d45559";
    hash = "sha256-HmDz5BxXfC1jev2N3Klg2tlkVGXweRmQLQeEgkzJ8Vc=";
    meta.description = "A ppx rewriter that generates functions to copy local values to the global heap";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_hash = janePackage {
    pname = "ppx_hash";
    rev = "62c3e802a5e04c76972d25492c2330762339f552";
    hash = "sha256-ozv39Sc+2y6VLwpf7F3K0B07zQqIEUr+TbQNpoxzKo4=";
    meta.description = "A ppx rewriter that generates hash functions from type expressions and definitions";
    propagatedBuildInputs = [
      base_internalhash_types
      basement
      ppx_compare
      ppx_helpers
      ppx_sexp_conv
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_helpers = janePackage {
    pname = "ppx_helpers";
    rev = "bc62e9b5802fa4b6192f9c64cd880f1159ddac86";
    hash = "sha256-Y3IsZT5mzbnmAmAo9yZMouicglJ8b2QJTDEjbABx4Ew=";
    meta.description = "Miscellaneous helpers for writing PPXes";
    propagatedBuildInputs = [
      base_internalhash_types
      basement
      nonempty_list_type
      ppx_enumerate
      ppxlib
      ppxlib_jane
      sexplib0
    ];
  };

  ppx_here = janePackage {
    pname = "ppx_here";
    rev = "57f88923e5d121f37e66cb5e330074376f4e07ff";
    hash = "sha256-KDJGmzoW396+NoM2mjW4aJute+RSTPvWmyGbL1PNLxA=";
    meta.description = "Expands [%here] into its location";
    doCheck = false;
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_ignore_instrumentation = janePackage {
    pname = "ppx_ignore_instrumentation";
    rev = "88234bd0d831c2d3b1a6d71ed45e809a268166ec";
    hash = "sha256-CjPfEKEzWCJuCSeFXP4YX92NfsOfrkWIuLvYpl+h7ZQ=";
    meta.description = "Ignore Jane Street specific instrumentation extensions";
    propagatedBuildInputs = [
      ppxlib
    ];
  };

  ppx_inline_test = janePackage {
    pname = "ppx_inline_test";
    rev = "b808775f5e02419bc3e00e8156d63b6b1fad1fd1";
    hash = "sha256-MYaoFkOLp//7gav2o2p1z+ztcptZzIYNTFRTclndmwQ=";
    meta.description = "Syntax extension for writing in-line tests in ocaml code";
    doCheck = false;
    propagatedBuildInputs = [
      base
      basement
      ppx_helpers
      ppxlib
      ppxlib_jane
      sexplib0
      time_now
    ];
  };

  ppx_int63_literal = janePackage {
    pname = "ppx_int63_literal";
    rev = "86e7042ca70f409854e63d82f020f921ba083307";
    hash = "sha256-7vlAyEhu6UUoYoTqcAo3APv2r3PsFiqTQpLPf6irRDI=";
    meta.description = "Syntax extension for writing int63 literals";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
    ];
  };

  ppx_jane = janePackage {
    pname = "ppx_jane";
    rev = "243588799748b6db6ae374bbfb9b4c3668834392";
    hash = "sha256-SyzyTBiSiK8lt+HtJoIn5wghrhl3cMlK26zTDqSInh4=";
    meta.description = "Standard Jane Street ppx rewriters";
    doCheck = false;
    propagatedBuildInputs = [
      base_quickcheck
      ppx_assert
      ppx_base
      ppx_bench
      ppx_bin_prot
      ppx_custom_printf
      ppx_debug_assert
      ppx_disable_unused_warnings
      ppx_expect
      ppx_fields_conv
      ppx_fixed_literal
      ppx_here
      ppx_ignore_instrumentation
      ppx_inline_test
      ppx_int63_literal
      ppx_let
      ppx_log
      ppx_module_timer
      ppx_optional
      ppx_pipebang
      ppx_sexp_message
      ppx_sexp_value
      ppx_shorthand
      ppx_stable
      ppx_stable_witness
      ppx_string
      ppx_string_conv
      ppx_template
      ppx_tydi
      ppx_typed_fields
      ppx_typerep_conv
      ppx_var_name
      ppx_variants_conv
      ppxlib
    ];
  };

  ppx_js_style = janePackage {
    pname = "ppx_js_style";
    rev = "79fa67f547d82da22d09c3915ceef02e809464fb";
    hash = "sha256-Fi6ndhKCpLSPJA62yWRSgNgSJFtVrqy8MLKklk28/rg=";
    meta.description = "Code style checker for Jane Street Packages";
    propagatedBuildInputs = [
      ocaml-compiler-libs
      odoc-parser
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_jsonaf_conv = janePackage {
    pname = "ppx_jsonaf_conv";
    rev = "35d70d33ff85d954674bc890e4025716988edcae";
    hash = "sha256-23FwOH/1wZ0uy5TqS3qZ5QtsjvA2DT0B1ssj+g8PAzw=";
    meta.description = "[@@deriving] plugin to generate Jsonaf conversion functions";
    propagatedBuildInputs = [
      basement
      capitalization
      jsonaf
      ppx_helpers
      ppx_template
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_let = janePackage {
    pname = "ppx_let";
    rev = "302c221fb94c26b5bc9a5d20446b00c4fedcd4dc";
    hash = "sha256-7YU0wAvOZzJcGDNnxxmj7DZdNoz0yagnJfOoudZO4hM=";
    meta.description = "Monadic let-bindings";
    doCheck = false;
    propagatedBuildInputs = [
      ppx_helpers
      ppx_here
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_log = janePackage {
    pname = "ppx_log";
    rev = "053ebed45b783164866bee74404c65d5e00789c1";
    hash = "sha256-hrhU4/7Hwk+WmKjcf2tJ87PICCsOcZcv958sHZXVP08=";
    meta.description = "Ppx_sexp_message-like extension nodes for lazily rendering log messages";
    propagatedBuildInputs = [
      base
      ppx_compare
      ppx_enumerate
      ppx_expect
      ppx_helpers
      ppx_here
      ppx_let
      ppx_sexp_conv
      ppx_sexp_message
      ppx_sexp_value
      ppx_string
      ppx_template
      ppxlib
      sexplib
    ];
  };

  ppx_module_timer = janePackage {
    pname = "ppx_module_timer";
    rev = "028b89e214af369a255c049241df5d27b3b17043";
    hash = "sha256-WCTgBQDyaatRlw1TQHVf54KPwOtYCqhLk1su68Xwty8=";
    meta.description = "Ppx rewriter that records top-level module startup times";
    propagatedBuildInputs = [
      base
      ppx_base
      ppx_helpers
      ppxlib
      ppxlib_jane
      stdio
      time_now
    ];
  };

  ppx_optcomp = janePackage {
    pname = "ppx_optcomp";
    rev = "7c77bcef4643bed36e2c2e63c176ea39bd2cbef0";
    hash = "sha256-Knc+isrDcvMm15uxxUHrHrc0aDORAtACaxiNxJi5vpk=";
    meta.description = "Optional compilation for OCaml";
    propagatedBuildInputs = [
      ocaml-compiler-libs
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_optional = janePackage {
    pname = "ppx_optional";
    rev = "49b132a7ac2124fcdc8d4dafad66c0f18d64687d";
    hash = "sha256-upXzSdpbH4c3K6RklX1sQwOv5Jvv7H0z5uoiPu9E+m4=";
    meta.description = "Pattern matching on flat options";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_pattern_bind = janePackage {
    pname = "ppx_pattern_bind";
    rev = "5e63ee57507d6772f0e4f3bdbe74a65d13972ca5";
    hash = "sha256-4gzUxTndBG1GFJQEkP9yNWtoVhjby40sXBogc3ORk1o=";
    meta.description = "A ppx for writing fast incremental bind nodes in a pattern match";
    propagatedBuildInputs = [
      ppx_helpers
      ppx_let
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_pipebang = janePackage {
    pname = "ppx_pipebang";
    rev = "fcf514045a60f6e005cf1a42134d17cb210d06d5";
    hash = "sha256-Jkkk+q5LZ1wJVxPZ6hIYHQEzYuy5ENR6RfVXuBuE0v8=";
    meta.description = "A ppx rewriter that inlines reverse application operators `|>` and `|!`";
    propagatedBuildInputs = [
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_portable = janePackage {
    pname = "ppx_portable";
    rev = "25e2f5fa92c03dc415745a29c3ae68e5128921ad";
    hash = "sha256-12OWG74VYCDe5fV2PJCVOkASTzIrMkqGD08raPqlRLY=";
    meta.description = "Syntactic help for writing portable code, especially Portable_lazy values";
    propagatedBuildInputs = [
      base
      ppx_js_style
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_quick_test = janePackage {
    pname = "ppx_quick_test";
    rev = "f351cc106a12f10097a1e41535eab127d28bc1f0";
    hash = "sha256-SOE87OSCBy2dGiHcBmsrP1tlTGM6D3in9zBTIrr1AnM=";
    meta.description = "Spiritual equivalent of let%expect_test, but for property based tests as an ergonomic wrapper to write quickcheck tests";
    propagatedBuildInputs = [
      async
      async_kernel
      base
      base_quickcheck
      core
      expect_test_helpers_async
      expect_test_helpers_base
      nonempty_list_type
      ocaml-compiler-libs
      ppx_expect
      ppx_helpers
      ppx_here
      ppx_inline_test
      ppx_jane
      ppx_sexp_conv
      ppx_sexp_message
      ppxlib
      ppxlib_jane
      stdio
    ];
  };

  ppx_sexp_conv = janePackage {
    pname = "ppx_sexp_conv";
    rev = "a8cbd5d920a15c8a3a7c848b2e869539f3f26bac";
    hash = "sha256-LCK9fzNcfS+RohDSFwrZmFMoEtna26c/aS55SOW41YI=";
    meta.description = "[@@deriving] plugin to generate S-expression conversion functions";
    propagatedBuildInputs = [
      basement
      ppx_helpers
      ppxlib
      ppxlib_jane
      sexplib0
    ];
  };

  ppx_sexp_message = janePackage {
    pname = "ppx_sexp_message";
    rev = "118ba21aa09b22d0444da809e539e02b05b6c394";
    hash = "sha256-0sFz9mIn9yibJI2Y/NZvDh6UGhX6VVnLGdUKnAXILts=";
    meta.description = "A ppx rewriter for easy construction of s-expressions";
    doCheck = false;
    propagatedBuildInputs = [
      ppx_helpers
      ppx_here
      ppx_sexp_conv
      ppxlib
    ];
  };

  ppx_sexp_value = janePackage {
    pname = "ppx_sexp_value";
    rev = "8cb1388f46a81fa0b769659867c0bb982a06e080";
    hash = "sha256-uO4hmmtGYTD/SpRC1Ac+epQZk8/F87hVDwxgnM7eXyE=";
    meta.description = "A ppx rewriter that simplifies building s-expressions from ocaml values";
    propagatedBuildInputs = [
      ppx_helpers
      ppx_here
      ppx_sexp_conv
      ppxlib
    ];
  };

  ppx_shorthand = janePackage {
    pname = "ppx_shorthand";
    rev = "83022f03cedfe89e1555666653e82dd7a22e81e1";
    hash = "sha256-uzWk68Yj21XV3K8cLiW9s9YjPEUysVXOu1wClWcOuOs=";
    meta.description = "A grab-bag of small but useful AST transformations";
    propagatedBuildInputs = [
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_stable = janePackage {
    pname = "ppx_stable";
    rev = "8ca660fe6302f252a49a9e750b899260e3529a99";
    hash = "sha256-Cp5RhVcNl+n50nygrV1E1x7cpxVd0xVSW0lVtKufr+Q=";
    meta.description = "Stable types conversions generator";
    propagatedBuildInputs = [
      base
      ppx_helpers
      ppx_template
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_stable_witness = janePackage {
    pname = "ppx_stable_witness";
    rev = "092d09b894726bd29f9a2992c341681f8a3ed0b4";
    hash = "sha256-RUhm/W9uIKOcRtutOxUMuWGcueL4wVidMZgJtbG1XiM=";
    meta.description = "";
    propagatedBuildInputs = [
      basement
      ppx_helpers
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_string = janePackage {
    pname = "ppx_string";
    rev = "61a576f19c9c677775f7cfb6646693e216d9ab45";
    hash = "sha256-LZn8xG1gm68pTA9kxuFzcgGu5Z8rT8DZfFYbafJhF8M=";
    meta.description = "Ppx extension for string interpolation";
    propagatedBuildInputs = [
      ppx_base
      ppx_helpers
      ppx_template
      ppxlib
    ];
  };

  ppx_string_conv = janePackage {
    pname = "ppx_string_conv";
    rev = "a07cd4a762097d8bcf85b1602a8774960e78f748";
    hash = "sha256-njOS8M+bp76yiVkQcVO/3gTpwfI4vuPwM09zHPwAsHs=";
    meta.description = "Ppx extension for generating of_string & to_string";
    propagatedBuildInputs = [
      base
      capitalization
      ppx_helpers
      ppx_let
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_template = janePackage {
    pname = "ppx_template";
    rev = "bf2e63d942c862366d3d51df569f2d94f875572b";
    hash = "sha256-DCmAT0/Cp8/b7jOVF7p1M4PS3KKnu1lwOJtX+tiAhFY=";
    meta.description = "C++-style templates for kind, mode, modality, and allocator polymorphism";
    propagatedBuildInputs = [
      nonempty_list_type
      ppx_helpers
      ppxlib
      ppxlib_jane
      sexplib0
    ];
  };

  ppx_tydi = janePackage {
    pname = "ppx_tydi";
    rev = "8c13d01a9dc50b28281caeb39d9a7cbfaaa63045";
    hash = "sha256-XEZgS8DSZSIXcbQwXRV2wrcYPgTSTFXcxl/liUugZ2I=";
    meta.description = "Let expressions, inferring pattern type from expression";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
    ];
  };

  ppx_typed_fields = janePackage {
    pname = "ppx_typed_fields";
    rev = "cfe235a77910934c4d48ae22cca2bc593debf498";
    hash = "sha256-3xFA3B2RJL5OIx/eQGsvfFrXTGBxPeVA42yjsrKF0jY=";
    meta.description = "GADT-based field accessors and utilities";
    propagatedBuildInputs = [
      base
      ppx_base
      ppx_compare
      ppx_enumerate
      ppx_globalize
      ppx_hash
      ppx_helpers
      ppx_pipebang
      ppx_sexp_conv
      ppx_sexp_message
      ppx_string
      ppx_template
      ppxlib
      ppxlib_jane
      sexplib
      sexplib0
      univ_map
    ];
  };

  ppx_typerep_conv = janePackage {
    pname = "ppx_typerep_conv";
    rev = "405e7e4ea4f5100b41bdd16a4d6732a79a7925fc";
    hash = "sha256-VSWZGhnB1F8kTkzR9SBCWplvXSUcp5agx5cliFl6sBw=";
    meta.description = "Generation of runtime types from type declarations";
    propagatedBuildInputs = [
      ppx_helpers
      ppx_let
      ppxlib
      ppxlib_jane
      typerep
    ];
  };

  ppx_var_name = janePackage {
    pname = "ppx_var_name";
    rev = "7d2a56282451e03f5b297411e22e96fb348a3b11";
    hash = "sha256-vCETn2NnEgLhbISdCOHGqqnHQDET/yl+hzFbWlrqTc4=";
    meta.description = "Allows you to reference the OCaml variable name in RHS expressions";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
    ];
  };

  ppx_variants_conv = janePackage {
    pname = "ppx_variants_conv";
    rev = "d999f95aa8de85ba2c3eeb2362d1c4a7a6e8582d";
    hash = "sha256-ConejkC/ssMCIEVa5WIlyjqGb00rv9phReGK1lOYsS0=";
    meta.description = "Generation of accessor and iteration functions for ocaml variant types";
    propagatedBuildInputs = [
      ppx_helpers
      ppxlib
      ppxlib_jane
      variantslib
    ];
  };

  ppx_yojson_conv = janePackage {
    pname = "ppx_yojson_conv";
    rev = "208ce12b073220d1922d152ba2a9e92a2cfc2bd6";
    hash = "sha256-c3pPh1hEnbKXBCsEWKh/31qpFBPE7t7pl3bxk7hH/i0=";
    meta.description = "[@@deriving] plugin to generate Yojson conversion functions";
    propagatedBuildInputs = [
      capitalization
      ppx_helpers
      ppx_yojson_conv_lib
      ppxlib
      ppxlib_jane
    ];
  };

  ppx_yojson_conv_lib = janePackage {
    pname = "ppx_yojson_conv_lib";
    rev = "493400a13fb35987b141274dfc379b458214b529";
    hash = "sha256-EwxZ+LCV20a/5yAl2A6PJeepuqqWMvzSEwbjat4u7TY=";
    meta.description = "Runtime lib for ppx_yojson_conv";
    propagatedBuildInputs = [
      basement
      yojson
    ];
  };

  ppxlib_jane = janePackage {
    pname = "ppxlib_jane";
    rev = "12f773e1ea623403e4ec280c76954f86d89b95ae";
    hash = "sha256-xh5Uxha9aJ80qAXRKC8o/03bUi5UNzNczcU4yiCXI+o=";
    meta.description = "Utilities for working with Jane Street AST constructs";
    propagatedBuildInputs = [
      ppxlib_ast
    ];
  };

  profunctor = janePackage {
    pname = "profunctor";
    rev = "14d3cddb10a2be247b6052e51fb520abfbb1d793";
    hash = "sha256-pCDMM23XXshbzafg6g298FPs0no+de7oMDhqF34/7Fc=";
    meta.description = "A library providing a signature for simple profunctors and traversal of a record";
    propagatedBuildInputs = [
      base
      ppx_jane
      record_builder
    ];
  };

  protocol_version_header = janePackage {
    pname = "protocol_version_header";
    rev = "77507594b1cd434d96fca43fdf5c2a09fe0a43ff";
    hash = "sha256-xZKRELdqVvrE1k6kWUUAJkk+1o35YjMHolnIybkrDSQ=";
    meta.description = "Protocol versioning";
    propagatedBuildInputs = [
      core
      ppx_jane
      ppx_stable_witness
    ];
  };

  re2 = janePackage {
    pname = "re2";
    rev = "6b63e9063d6944c46794b5d3489f46ce555279a0";
    hash = "sha256-cjAx8ALdAjtCy+3S68+5BHNCvlVVrRIwgoGqAZZgcak=";
    meta.description = "OCaml bindings for RE2, Google's regular expression library";
    prePatch = ''
      substituteInPlace src/re2_c/dune --replace-fail 'CXX=g++' 'CXX=c++'
    '';
    propagatedBuildInputs = [
      core
      jane_rope
      ppx_jane
      ppx_stable_witness
      regex_parser_intf
    ];
  };

  record_builder = janePackage {
    pname = "record_builder";
    rev = "f8d90d8cd1a59b010bb3317ae9b915295ae2928b";
    hash = "sha256-JgcH3lmdh3LqYnKHKbmXLPovYhMqqw1YXvM+ev6bR+c=";
    meta.description = "A library which provides traversal of records with an applicative";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  redis-async = janePackage {
    pname = "redis-async";
    rev = "97f9a58174242b808650e9e228464980f6d49cce";
    hash = "sha256-94P6hxMODiEqU2zsVMKR10UKtvCQ4HQLcRknxv/KIKo=";
    meta.description = "Redis client for Async applications";
    propagatedBuildInputs = [
      async
      bignum
      core
      core_kernel
      ppx_jane
    ];
  };

  regex_parser_intf = janePackage {
    pname = "regex_parser_intf";
    rev = "8ca70692301a60ac5b928ebaec36a9dc97a57c73";
    hash = "sha256-cHKn+MXsGNbQTkqlhy9t9BTds4WNJEkTTa0N1nRSn8Y=";
    meta.description = "Interface shared by Re_parser and Re2.Parser";
    propagatedBuildInputs = [
      base
    ];
  };

  resource_cache = janePackage {
    pname = "resource_cache";
    rev = "bd9018266823bb4f2f57322fcaeaaad4f89de5bf";
    hash = "sha256-w2L/yeEmLEyoEPN8GvsFfSXB+Py0YymQRSldmYk5ugI=";
    meta.description = "General resource cache";
    propagatedBuildInputs = [
      async_kernel
      async_rpc_kernel
      core
      ppx_jane
    ];
  };

  roundtrippable_command_param = janePackage {
    pname = "roundtrippable_command_param";
    rev = "ad09d86dfbae570ad61dd86ff274424bd754e881";
    hash = "sha256-nQKmhnboWbUXtEwZUvFvyirxT6QrCBoItYqXhoKQECs=";
    meta.description = "A library for building Command.Param.t values that can roundtrip to command-line arguments";
    propagatedBuildInputs = [
      base
      core
      core_kernel
      file_path
      ppx_helpers
      ppx_jane
      ppxlib
      ppxlib_jane
      profunctor
      univ_map
    ];
  };

  semantic_version = janePackage {
    pname = "semantic_version";
    rev = "102463a120e1bac6117382c83dbef38391c9f0fd";
    hash = "sha256-GhBKgRTaGL4tOnALYgIGef/Pi9OO9GrIb4PEKPCcWIo=";
    meta.description = "Semantic versioning";
    propagatedBuildInputs = [
      core
      ppx_jane
      re
    ];
  };

  sexp = janePackage {
    pname = "sexp";
    rev = "8304429f5bd66df1de9008a4f1c30757273ce4f8";
    hash = "sha256-czmDG6N9fAw+fu7d05UaGyvQsjI8zcIgVMZZBnbjohw=";
    meta.description = "S-expression swiss knife";
    propagatedBuildInputs = [
      angstrom
      async
      base
      core
      core_kernel
      core_unix
      csvfields
      jsonaf
      parsexp
      ppx_jane
      re2
      sexp_diff
      sexp_macro
      sexp_pretty
      sexp_select
      sexplib
      shell
    ];
  };

  sexp_diff = janePackage {
    pname = "sexp_diff";
    rev = "86c19bedfc56ccdff9cae9fdb5a1b41591cc57fb";
    hash = "sha256-yFbxBoie1WfPkkFtBkDHVX9u34piMB79uacykQ/Ch28=";
    meta.description = "Code for computing the diff of two sexps";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  sexp_grammar = janePackage {
    pname = "sexp_grammar";
    rev = "180c76c43ebd89e55e6be1dc7bbc80f5b909dee2";
    hash = "sha256-XCqR9oxoAYACllyp3hArxH+AnnOHaFby14X9NPQQyHc=";
    meta.description = "Sexp grammar helpers";
    propagatedBuildInputs = [
      async_rpc_kernel
      base
      bignum
      core
      dedent
      expect_test_helpers_base
      parsexp_prefix
      ppx_bin_prot
      ppx_compare
      ppx_hash
      ppx_jane
      ppx_let
      ppx_sexp_conv
      ppx_sexp_message
      ppx_template
      ppxlib
      zarith
    ];
  };

  sexp_macro = janePackage {
    pname = "sexp_macro";
    rev = "cbfe2fdd9f2ec457d85aaa934d4e1d8861877044";
    hash = "sha256-VYD72Kb10LGysIuE/Ndw1SN15Pbnn5oUJNmaPB4qZWA=";
    meta.description = "Sexp macros";
    propagatedBuildInputs = [
      async
      core
      ppx_jane
      sexplib
    ];
  };

  sexp_pretty = janePackage {
    pname = "sexp_pretty";
    rev = "16a3fd2877c62428ecf0de031e33a702bf0bb8a7";
    hash = "sha256-svqO5mMQQeok7pe/6vlWTWYDa01II4Df/pyZcrMn/d8=";
    meta.description = "S-expression pretty-printer";
    propagatedBuildInputs = [
      base
      parsexp
      ppx_base
      re
      sexplib
    ];
  };

  sexp_select = janePackage {
    pname = "sexp_select";
    rev = "41d050f4a8e148f145dc52e52a164f61516b5afa";
    hash = "sha256-61k2mlDBlMu85bnRO9VqUhTgnOScpU0iV3VvuDcZIss=";
    meta.description = "A library to use CSS-style selectors to traverse sexp trees";
    propagatedBuildInputs = [
      base
      core_kernel
      parsexp
      ppx_jane
    ];
  };

  sexp_type = janePackage {
    pname = "sexp_type";
    rev = "98c8ea4b9a7866bbd05069b020a12f273e96c915";
    hash = "sha256-08tjjzO+3UyLnhPIdGoAveWXscjMtG/+43yR9oOE1yg=";
    meta.description = "Sexp type";
    propagatedBuildInputs = [
      basement
    ];
  };

  sexplib = janePackage {
    pname = "sexplib";
    rev = "e4dc4231b213fa71ab3034581a992a215a6899a4";
    hash = "sha256-pa7o8xZt3xZyg8ERYA1CjEfdBrdO3JGF9TwCEDp//XA=";
    meta.description = "Library for serializing OCaml values to and from S-expressions";
    propagatedBuildInputs = [
      basement
      parsexp
      sexplib0
    ];
    buildInputs = [
      num
    ];
  };

  sexplib0 = janePackage {
    pname = "sexplib0";
    rev = "1881eb81ea2d842ac62a112a3d95abb9201fbce8";
    hash = "sha256-h1R3BwIQW2KsrXugIByhpKf+gnEm3xv7R36Qj9X3SVc=";
    meta.description = "Library containing the definition of S-expressions and some base converters";
    propagatedBuildInputs = [
      basement
      sexp_type
    ];
  };

  shell = janePackage {
    pname = "shell";
    rev = "35c9a5b605e02288f138b324ea56bf35cb5223d3";
    hash = "sha256-MAjd6YWKXfpmfvozVXCrdO9jdm/2iN9DDgXfVShaB9o=";
    meta.description = "Yet another implementation of fork&exec and related functionality";
    checkInputs = [ ounit ];
    propagatedBuildInputs = [
      basement
      core
      core_unix
      jst-config
      ppx_jane
      spawn
      textutils
    ];
  };

  shexp = janePackage {
    pname = "shexp";
    rev = "0ce26fe38e5316db89bfe0c5badb7386eda02448";
    hash = "sha256-xJbn/noR4XUykUH8MkurJZ+uAFiH3ILhnoxEkoMmKGA=";
    meta.description = "Process library and s-expression based shell";
    propagatedBuildInputs = [
      posixat
      sexplib0
      spawn
    ];
  };

  small_numbers_shim = janePackage {
    pname = "small_numbers_shim";
    rev = "633b35c01ae35e0bbd56a71cfe624daf145f34c4";
    hash = "sha256-XZgpxfYKYBBTWkhlK+CIixJkmUavWYxgz2LQRgDQDLk=";
    meta.description = "Shim for OxCaml small number types";
  };

  # Not in the preview set: oxopam packages spawn as a patched v0.17.0.
  spawn = janePackage {
    pname = "spawn";
    version = "0.17.0+ox";
    rev = "085ea6d333be59451c5fde6b50d9e4e1264fbb9c";
    hash = "sha256-IBQWLbG5u2xXd9mmxNgLw472FEExPiOReYFLiKgnt3M=";
    meta.description = "Spawning sub-processes";
    patches = patchesFor patchSets.spawn;
    doCheck = false; # the tests need ppx_expect, which is above spawn here
  };

  splay_tree = janePackage {
    pname = "splay_tree";
    rev = "46c488ed23b435afeb2629ffce0dfa9ec339dc8f";
    hash = "sha256-ZI6RdSr926cUeJdrUZiONXik9/W/BL4EJ14LzLocl1U=";
    meta.description = "A splay tree implementation";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  splittable_random = janePackage {
    pname = "splittable_random";
    rev = "2d813edfea0e695137faa2192465c3e13f66831d";
    hash = "sha256-cMf1AAPBfLrfTi6aXHwuMunrVQt+DgRYyi/OuBxWtF8=";
    meta.description = "PRNG that can be split into independent streams";
    doCheck = false;
    propagatedBuildInputs = [
      base
      basement
      capsule0
      ppx_assert
      ppx_bench
      ppx_inline_test
      ppx_sexp_message
      ppx_template
    ];
  };

  stdio = janePackage {
    pname = "stdio";
    rev = "79b9129e9bf8b4c66e955d8589e4d2feefcb3303";
    hash = "sha256-/qscMelc3p9NUd5yzanaEpFh00Ize4YX5jAZDUcR8p4=";
    meta.description = "Standard IO library for OCaml";
    propagatedBuildInputs = [
      base
      sexplib0
    ];
  };

  stored_reversed = janePackage {
    pname = "stored_reversed";
    rev = "ed1f12c6ef70cd87e8395eda97f27ce102dfa25e";
    hash = "sha256-F0Jbt/il+aZIHaCHwo6efmf9+UmDRmhsB81iS+heKBg=";
    meta.description = "A library for representing a list temporarily stored in reverse order";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  streamable = janePackage {
    pname = "streamable";
    rev = "897fc9ab7526fe6abe1fe6269cc4a49aa6c8b7c0";
    hash = "sha256-exsOUbO1LLZ9KA7OdOKYNBlOxnS25SzscmMADAmVJDw=";
    meta.description = "A collection of types suitable for incremental serialization";
    propagatedBuildInputs = [
      async_kernel
      async_rpc_kernel
      base
      bin_prot
      core
      core_kernel
      ppx_helpers
      ppx_jane
      ppxlib
      ppxlib_jane
    ];
  };

  string_dict = janePackage {
    pname = "string_dict";
    rev = "a30285e34ca4b04bfed0de13d8e505035f1abde8";
    hash = "sha256-ubWbFFNACMgAQbMBhtzyDxd0RwdBKoA+kw3Ey1rg6Ok=";
    meta.description = "Efficient static string dictionaries";
    propagatedBuildInputs = [
      base
      basement
      ppx_compare
      ppx_hash
    ];
  };

  testable_timeout = janePackage {
    pname = "testable_timeout";
    rev = "ddadc1ab2ba1fbb92c7f02389acc51b8f3f8b169";
    hash = "sha256-egQC0GXrviD3LN9bWLjGGmVwBbJ3qlgjAzFL3+Rt6Gk=";
    meta.description = "An API like the browser's setTimeout, but driven by an overridable async time source";
    propagatedBuildInputs = [
      async_kernel
      core
      js_of_ocaml-ppx
      ppx_jane
    ];
  };

  textutils = janePackage {
    pname = "textutils";
    rev = "1593990c02c69dcd74f4f43a5c68594419fe1ace";
    hash = "sha256-H56X5SxC+mi8/n1XVWGx299AmKsPIXt8l/lFxHEUdrA=";
    meta.description = "Text output utilities";
    propagatedBuildInputs = [
      core
      core_kernel
      core_unix
      ppx_jane
      uutf
    ];
  };

  textutils_kernel = janePackage {
    pname = "textutils_kernel";
    rev = "58d6eea86545dade4de0e66a70bc1af29daab792";
    hash = "sha256-gYcm2ei48MZZyGERJSZve5Yu8IiDTKu+I9/0POzaArc=";
    meta.description = "Text output utilities";
    propagatedBuildInputs = [
      core
      ppx_jane
      uutf
    ];
  };

  tilde_f = janePackage {
    pname = "tilde_f";
    rev = "b831d4ffa6d73e4cb3a208dbc7c3e2d5633ad5b8";
    hash = "sha256-yjoQZ5qd4KPPGfgE5NCWXFKs0XriF0AfngiX28BuQu0=";
    meta.description = "Provides a let-syntax for continuation-passing style";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  time_now = janePackage {
    pname = "time_now";
    rev = "e53440d4219124bc34613fff0079554f850aba7f";
    hash = "sha256-cCJbU0fJlpc4+ur4+W0P9owvwmlctZvrDmeaIzaPR5M=";
    meta.description = "Reports the current time";
    propagatedBuildInputs = [
      base
      jane-street-headers
      jst-config
      ppx_optcomp
    ];
  };

  timezone = janePackage {
    pname = "timezone";
    rev = "f9880eded6f6e76360ceaf1fda54887ab0de98bb";
    hash = "sha256-wwbKSP/oJVXRHnon3rQS10WtYjq16XyqrpXqMd+Z3zY=";
    meta.description = "Time-zone handling";
    propagatedBuildInputs = [
      core
      ppx_jane
    ];
  };

  toplayer = janePackage {
    pname = "toplayer";
    rev = "120006216dbb57aee01107748f37863a7c65a52d";
    hash = "sha256-n8W3r/w2lN/YkL7rWbRFc5QSAoIahZnKiyoZKhwJj8E=";
    meta.description = "OCaml bindings for the floating positioning library for 'toplevel' virtual dom components";
    propagatedBuildInputs = [
      am_running_how_js
      core
      gen_js_api
      incr_dom
      js_of_ocaml
      js_of_ocaml-ppx
      ppx_css
      ppx_jane
      sexplib
      testable_timeout
      virtual_dom
    ];
  };

  topological_sort = janePackage {
    pname = "topological_sort";
    rev = "487fc298f7e521a56fc6791472fcba2384413c45";
    hash = "sha256-3IkXq35DR3Fv7x6WvyIU5JRAyCRZvln/wokuJ7NLD/Y=";
    meta.description = "Topological sort algorithm";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  typerep = janePackage {
    pname = "typerep";
    rev = "9a366bf011d970de2e61900c3c0a8b5eb3985262";
    hash = "sha256-I0lG5jPB3aw8hGGV/ycDKTrTUegN8ztVDKVJuMyqbcg=";
    meta.description = "Typerep is a library for runtime types";
    propagatedBuildInputs = [
      base
      basement
      portable
      ppx_template
      small_numbers_shim
    ];
  };

  unboxed = janePackage {
    pname = "unboxed";
    rev = "4b1c656acbe2d27a0a407b58a3d8a3bac420d591";
    hash = "sha256-U5+I4lv9UrPBcj4fGNCSNwmYxyOp7G28jYZfAAo/atI=";
    meta.description = "Unboxed types for OxCaml";
    propagatedBuildInputs = [
      base
      bin_prot
      core
      float_array
      ocaml_intrinsics_kernel
      ppx_box
      ppx_jane
      sexplib
    ];
  };

  unboxed_datatypes = janePackage {
    pname = "unboxed_datatypes";
    rev = "e27e1eee5e8188ae789f8246d6ab290cf2bcf2ec";
    hash = "sha256-hlPJvGtMWSwd/DCBPi0NYEiwpjtFLnm3wQRD5rGDqIQ=";
    meta.description = "OxCaml Unboxed Datatypes";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  unique = janePackage {
    pname = "unique";
    rev = "d7c055e02147257b208086315b05a6f748563700";
    hash = "sha256-Q/m7GsgdhOGhSv3BKhL0D7pzkEsz5jMLM6uIIsbLKU8=";
    meta.description = "Unique value containers for OxCaml";
    propagatedBuildInputs = [
      basement
      ppx_template
    ];
  };

  univ_map = janePackage {
    pname = "univ_map";
    rev = "c8e3f1b141f1fbaa5aaf80e70db63f4a080904b7";
    hash = "sha256-vF6he1QdFMnYFgwE5IrPX/y6t/mjUILg8BMvt8ETiZM=";
    meta.description = "Universal/heterogeneous maps, useful for storing values of arbitrary type in a single map";
    doCheck = false;
    propagatedBuildInputs = [
      base
      ppx_base
      ppx_here
      ppx_inline_test
      ppx_sexp_message
      ppx_sexp_value
    ];
  };

  uopt = janePackage {
    pname = "uopt";
    rev = "04d77b99c8054d9e1c74a918c1f746a53695076d";
    hash = "sha256-aGrIu2HqJobJJT7AaYgAA9ay9GMkK7sNYcMWntt0DgU=";
    meta.description = "An [option]-like type that incurs no allocation, without requiring a reserved value in the underlying type";
    propagatedBuildInputs = [
      base
      ppx_jane
    ];
  };

  username = janePackage {
    pname = "username";
    rev = "d2b99b9154864e4033a8836b57f89704b02d2d1a";
    hash = "sha256-PhyOXNGH9Se23YrBh6DW9sdQAploZXpDVGhoKUJDqqs=";
    meta.description = "An identifier for a user";
    propagatedBuildInputs = [
      core
      ppx_template
    ];
  };

  username_kernel = janePackage {
    pname = "username_kernel";
    rev = "2b0f0a834b5c629e0bcc704d0b5effb7b80a506f";
    hash = "sha256-kN9qTcmpQFjZPjBnRogyXSf13458SjwlvOfcOBqTqac=";
    meta.description = "An identifier for a user (compatibility wrapper around [username])";
    propagatedBuildInputs = [
      ppx_template
      username
    ];
  };

  variantslib = janePackage {
    pname = "variantslib";
    rev = "863fe62e00e59c4ef29ce69fca7fe0f15e7378b8";
    hash = "sha256-rA2/ABnQBh4oJrC4ej+Ke00SOdha5U1qKbPBrQlIXWM=";
    meta.description = "Part of Jane Street's Core library";
    propagatedBuildInputs = [
      base
    ];
  };

  vcaml = janePackage {
    pname = "vcaml";
    rev = "bd6042c475e3d758434e3f2dcbe53924a8386f87";
    hash = "sha256-bOS+r5+nn2thSiVmBD/VzJY+CBNTnpk/ZBOq8D7Eyds=";
    meta.description = "OCaml bindings for the Neovim API";
    doCheck = false; # tests depend on nvim
    propagatedBuildInputs = [
      angstrom
      angstrom-async
      async
      async_kernel
      async_unix
      base_trie
      bigstringaf
      core
      core_kernel
      core_unix
      expect_test_helpers_async
      expect_test_helpers_base
      faraday
      jsonaf
      man_in_the_middle_debugger
      ppx_jane
      ppx_optcomp
      re
      semantic_version
      textutils
    ];
  };

  versioned_polling_state_rpc = janePackage {
    pname = "versioned_polling_state_rpc";
    rev = "ce715db95a3096356d769ccbad2670a075beafe3";
    hash = "sha256-ZgsS5I07RNKmdzB8lY1Mi3SFPY/3JOp5M0OKWjAhrlQ=";
    meta.description = "Helper functions for creating stable/versioned `Polling_state_rpc.t`s with babel";
    propagatedBuildInputs = [
      async_rpc_kernel
      babel
      core
      polling_state_rpc
      ppx_jane
    ];
  };

  virtual_dom = janePackage {
    pname = "virtual_dom";
    rev = "b9e97ccc3f6d2031f30190417dd64afbaab100a0";
    hash = "sha256-kmHLIVPlQiOPVCiRmcxuBDETf1J/lUGJdA7cQYt18RI=";
    meta.description = "OCaml bindings for the virtual-dom library";
    propagatedBuildInputs = [
      am_running_how_js
      async
      async_kernel
      base
      base64
      browser
      core
      core_kernel
      css_values
      gen_js_api
      js_of_ocaml
      js_of_ocaml-ppx
      lambdasoup
      ppx_jane
      sexplib
      stdio
      tyxml
      uri
    ];
  };

  zarith_stubs_js = janePackage {
    pname = "zarith_stubs_js";
    rev = "5d9b44e258a5ee6a699afc3c8684246f5bc5c1b2";
    doCheck = false;
    hash = "sha256-unBs0Bp4NAyCXbW925/p4CXCV5hCVcRyPRiTCNGb6pQ=";
    meta.description = "Javascripts stubs for the Zarith library";
  };

  zstandard = janePackage {
    pname = "zstandard";
    rev = "c7ccba431e3e512af92e1f21dd59a073cb8077ae";
    hash = "sha256-+z0NxGUevfphjzB2gYipmHVKlKOGWsFxd40iPPC4NWg=";
    meta.description = "OCaml bindings to Zstandard";
    propagatedBuildInputs = [
      core
      core_kernel
      ctypes
      integers
      ppx_jane
      zstd
    ];
  };
}
