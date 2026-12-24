{
  lib,
  buildDunePackage,
  fetchFromGitHub,
  dune-configurator,
  libmad,
}:

buildDunePackage (finalAttrs: {
  pname = "mad";
  version = "0.5.4";

  minimalOCamlVersion = "4.06";

  src = fetchFromGitHub {
    owner = "savonet";
    repo = "ocaml-mad";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Zv/yc0206zYPOzR0IJgkQXsyNi9vv1sTToXqBsdbPX8=";
  };

  buildInputs = [ dune-configurator ];
  propagatedBuildInputs = [ libmad ];

  meta = {
    homepage = "https://github.com/savonet/ocaml-mad";
    description = "Bindings for the mad library which provides functions for encoding wave audio files into mp3";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ dandellion ];
  };
})
