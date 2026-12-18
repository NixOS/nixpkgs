{
  lib,
  mkGendarmeEncoder,
  ppx_marshal_ext,
  otoml,
}:

mkGendarmeEncoder {
  propagatedBuildInputs = [
    ppx_marshal_ext
    otoml
  ];

  meta.description = "Marshal OCaml data structures to TOML using OTOML";
}
