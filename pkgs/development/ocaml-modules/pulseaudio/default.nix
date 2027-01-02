{
  lib,
  buildDunePackage,
  fetchFromGitHub,
  dune-configurator,
  pkg-config,
  pulseaudio,
}:

buildDunePackage (finalAttrs: {
  pname = "pulseaudio";
  version = "0.1.6";

  src = fetchFromGitHub {
    owner = "savonet";
    repo = "ocaml-pulseaudio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0A3mYH+gDI37RgPdNbZ8WIapTyR6WpAQ/JTNyElvBGM=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ dune-configurator ];
  propagatedBuildInputs = [ pulseaudio ];

  meta = {
    homepage = "https://github.com/savonet/ocaml-pulseaudio";
    description = "Bindings to Pulseaudio client library";
    license = lib.licenses.lgpl21Only;
    maintainers = with lib.maintainers; [ dandellion ];
  };
})
