{
  lib,
  buildDunePackage,
  fetchFromGitHub,
  dune-configurator,
  alsa,
  ao,
  mad,
  pulseaudio,
  theora,
}:

buildDunePackage (finalAttrs: {
  pname = "mm";
  version = "0.8.8";

  duneVersion = "3";

  minimalOCamlVersion = "4.12";

  src = fetchFromGitHub {
    owner = "savonet";
    repo = "ocaml-mm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ty0ACc4YOIn+yHHVg5A6tT3IyEDX7iAPtopqCCMNaZQ=";
  };

  buildInputs = [ dune-configurator ];
  propagatedBuildInputs = [
    alsa
    ao
    mad
    pulseaudio
    theora
  ]; # ocamlsdl is blocked in nixpkgs from building for ocaml >= 4.06

  meta = {
    homepage = "https://github.com/savonet/ocaml-mm";
    description = "High-level library to create and manipulate multimedia streams";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ dandellion ];
  };
})
