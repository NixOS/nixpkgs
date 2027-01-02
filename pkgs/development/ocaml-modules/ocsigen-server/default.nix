{
  lib,
  buildDunePackage,
  fetchFromGitHub,
  which,
  ocaml,
  lwt_react,
  ssl,
  lwt_ssl,
  findlib,
  bigstringaf,
  lwt,
  cstruct,
  mirage-crypto,
  zarith,
  mirage-crypto-ec,
  ptime,
  mirage-crypto-rng,
  mtime,
  ca-certs,
  cohttp,
  cohttp-lwt-unix,
  re,
  logs-syslog,
  cryptokit,
  xml-light,
  ipaddr,
  bytesrw,
  makeWrapper,
}:

let
  caml_ld_library_path =
    lib.makeSearchPathOutput "dev" "lib/ocaml/${ocaml.version}/site-lib/stublibs"
      [
        bigstringaf
        lwt
        ssl
        cstruct
        mirage-crypto
        zarith
        mirage-crypto-ec
        ptime
        mirage-crypto-rng
        mtime
        ca-certs
        cryptokit
        re
      ];
in

buildDunePackage (finalAttrs: {
  version = "8.0.0";
  pname = "ocsigenserver";

  # ocsigenserver dynamically loads its extensions from its library directory,
  # so the library can't be split into a separate "dev" output.
  outputs = [ "out" ];

  src = fetchFromGitHub {
    owner = "ocsigen";
    repo = "ocsigenserver";
    tag = finalAttrs.version;
    hash = "sha256-uS5pX3zgIEM60kQD2vgMGw6MfAZAWPbOeUS4ou54VJg=";
  };

  nativeBuildInputs = [
    makeWrapper
    which
  ];
  buildInputs = [
    lwt_react
    findlib
  ];

  propagatedBuildInputs = [
    bytesrw
    cohttp
    cohttp-lwt-unix
    cryptokit
    ipaddr
    lwt_ssl
    re
    logs-syslog
    xml-light
  ];

  dontAddPrefix = true;
  dontAddStaticConfigureFlags = true;
  configurePlatforms = [ ];

  postInstall = ''
    make install.files
  '';

  postFixup = ''
    rm -rf $out/var/run
    wrapProgram $out/bin/ocsigenserver \
      --suffix CAML_LD_LIBRARY_PATH : "${caml_ld_library_path}"
  '';

  dontPatchShebangs = true;

  __structuredAttrs = true;

  meta = {
    homepage = "http://ocsigen.org/ocsigenserver/";
    description = "Full featured Web server";
    longDescription = ''
      A full featured Web server. It implements most features of the HTTP protocol, and has a very powerful extension mechanism that make very easy to plug your own OCaml modules for generating pages.
    '';
    license = lib.licenses.lgpl21Only;
    maintainers = [ lib.maintainers.gal_bolle ];
  };

})
