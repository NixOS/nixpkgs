{
  lib,
  buildDunePackage,
  fetchFromGitHub,

  zarith,
  ctypes,
  dune-configurator,
  fmt,
}:

buildDunePackage (finalAttrs: {
  pname = "camlid";
  version = "0.3";

  __structuredAttrs = true;

  minimalOCamlVersion = "4.14";

  src = fetchFromGitHub {
    owner = "bobot";
    repo = "camlid";
    tag = finalAttrs.version;
    hash = "sha256-OOgI+xWxkmCntOsCVfwz+2Wu5GV0AURqS1ChKJQTgoQ=";
  };

  propagatedBuildInputs = [
    dune-configurator
    fmt
  ];

  doCheck = true;

  meta = {
    description = "C Binding generator for OCaml inspired by camlidl";
    homepage = "https://github.com/bobot/camlid";
    license = lib.licenses.lgpl21Only;
    maintainers = with lib.maintainers; [ luc65r ];
  };
})
