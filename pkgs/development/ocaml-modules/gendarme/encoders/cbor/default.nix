{
  lib,
  mkGendarmeEncoder,
  cbor,
  ppx_marshal_ext,
}:

mkGendarmeEncoder {
  propagatedBuildInputs = [
    cbor
    ppx_marshal_ext
  ];

  meta.description = "Marshal OCaml data structures to CBOR";
}
