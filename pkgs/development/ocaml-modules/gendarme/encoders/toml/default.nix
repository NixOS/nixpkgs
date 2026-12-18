{
  lib,
  mkGendarmeEncoder,
  ppx_marshal_ext,
  gendarme-otoml,
}:

mkGendarmeEncoder {
  propagatedBuildInputs = [
    ppx_marshal_ext
    gendarme-otoml
  ];

  meta.description = "Metapackage for TOML marshalling using Gendarme";
}
