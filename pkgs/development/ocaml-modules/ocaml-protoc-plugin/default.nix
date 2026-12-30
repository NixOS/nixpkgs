{
  lib,
  fetchFromGitHub,
  buildDunePackage,
  pkg-config,
  protobuf,
  zarith,
  ppx_deriving,
  ppx_deriving_yojson,
  re,
  dune-site,
  dune-configurator,
  ppx_expect,
  ptime,
  base64,
  omd_2,
  uunf,
  uucp,
  uutf,
}:

buildDunePackage (finalAttrs: {
  pname = "ocaml-protoc-plugin";
  version = "6.3.0";

  src = fetchFromGitHub {
    owner = "andersfugmann";
    repo = "ocaml-protoc-plugin";
    rev = finalAttrs.version;
    hash = "sha256-FGECg2RUejTmJNi2BSZnuP78ctDEWOiVwCAcazhnoOw=";
  };
  nativeBuildInputs = [
    pkg-config
    protobuf
  ];
  propagatedBuildInputs = [
    base64
    ppx_expect
    ptime
  ];
  buildInputs = [
    zarith
    ppx_deriving
    ppx_deriving_yojson
    re
    dune-site
    protobuf
    omd_2
    uunf
    uucp
    uutf
  ];
  doCheck = true;
  checkInputs = [
    dune-configurator
  ];
  nativeCheckInputs = [
    protobuf
  ];
  # upstream forces std=c++17, but nixpkgs protobuf depends on abseil, which is
  # build on c++20, causing build failures with partial_ordering and multiple
  # types.
  preCheck = ''
    substituteInPlace test/dune --replace-fail "-std=c++17" "-std=c++20"
  '';

  meta = {
    description = "Maps google protobuf compiler to Ocaml types";
    homepage = "https://github.com/andersfugmann/ocaml-protoc-plugin";
    license = lib.licenses.asl20;
    longDescription = ''
      The goal of Ocaml protoc plugin is to create an
      up to date plugin for the google protobuf compiler
      (protoc) to generate Ocaml types and serialization
      and de-serialization function from a .proto file.
    '';
    maintainers = [ lib.maintainers.GirardR1006 ];
  };
})
