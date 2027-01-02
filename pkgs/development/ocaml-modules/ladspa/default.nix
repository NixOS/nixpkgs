{
  lib,
  buildDunePackage,
  fetchFromGitHub,
  dune-configurator,
  ladspa-header,
}:

buildDunePackage (finalAttrs: {
  pname = "ladspa";
  version = "0.2.3";

  src = fetchFromGitHub {
    owner = "savonet";
    repo = "ocaml-ladspa";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BE0q9qh4vyQVO5pgm02Syj6Km5HMppeKPEeYKa1cSsY=";
  };

  buildInputs = [ dune-configurator ];
  propagatedBuildInputs = [ ladspa-header ];

  meta = {
    homepage = "https://github.com/savonet/ocaml-alsa";
    description = "Bindings for the LADSPA API which provides audio effects";
    license = lib.licenses.lgpl21Only;
    maintainers = [ lib.maintainers.dandellion ];
  };
})
