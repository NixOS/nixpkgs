{
  lib,
  mkGendarmeEncoder,
  ppx_marshal_ext,
  msgpck,
}:

mkGendarmeEncoder {
  propagatedBuildInputs = [
    ppx_marshal_ext
    msgpck
  ];

  meta.description = "Marshal OCaml data structures to MessagePack";
}
